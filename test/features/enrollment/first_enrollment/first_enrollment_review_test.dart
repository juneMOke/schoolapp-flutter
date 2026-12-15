import 'package:dartz/dartz.dart';
import 'package:flutter/gestures.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_api.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/first_enrollment_results_area.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:sqflite_common/sqlite_api.dart';

import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_fields.dart';

import 'first_enrollment_harness.dart';

class _MockFirstEnrollment extends Mock implements FirstEnrollmentRepository {}

class _MockDb extends Mock implements Database {}

FirstEnrollmentRow _row(
  String id, {
  bool draft = false,
  bool suspended = false,
  bool completed = true,
}) => FirstEnrollmentRow(
  enrollmentId: id,
  studentId: 's$id',
  enrollmentType: 'NEW_ENROLLMENT',
  lastName: 'MBALA',
  surname: '',
  firstName: 'Eric',
  isFemale: false,
  enrollmentDate: '2026-09-05',
  isDraft: draft,
  isSuspended: suspended,
  isCompleted: completed,
);

Widget _app(Widget child) => MaterialApp(
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('fr'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

/// Les constats de la revue adverse, gardés.
void main() {
  test('se désactive : terminé, confirmé, pas encore désactivé', () {
    expect(_row('a').isSuspendable, isTrue);
    expect(_row('b', completed: false).isSuspendable, isFalse);
    expect(_row('c', suspended: true).isSuspendable, isFalse);
    expect(_row('d', draft: true).isSuspendable, isFalse);
  });

  testWidgets('un dossier web en cours : Désactiver grisé, il dit pourquoi', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        FeRowActions(
          row: _row('b', completed: false),
          callbacks: FeRowCallbacks(onOpen: (_) {}, onDeactivate: (_) {}),
        ),
      ),
    );
    expect(
      find.byTooltip(
        'Dossier encore en cours : il se désactive une fois terminé',
      ),
      findsOneWidget,
    );
  });

  test('un nom tapé survit au choix d’un niveau ou d’une page', () {
    final c = FeSearchControllers();
    addTearDown(c.dispose);
    const before = FirstEnrollmentQuery();
    c.sync(before);
    c.lastName.text = 'Mbala';
    c.sync(before.copyWith(levelId: 'p1', page: 2), from: before);
    expect(c.lastName.text, 'Mbala');
    // Une puce Nom effacée, elle, vide le champ.
    const withName = FirstEnrollmentQuery(lastName: 'Mbala');
    c.sync(const FirstEnrollmentQuery(), from: withName);
    expect(c.lastName.text, '');
  });

  testWidgets('la base illisible : une erreur et « Réessayer »', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        FirstEnrollmentResultsArea(
          state: const FirstEnrollmentListState(
            status: FirstEnrollmentLoadStatus.failure,
          ),
          pageWidth: 1000,
          seesFees: true,
          today: DateTime(2026, 9, 5),
          check: null,
          callbacks: FeRowCallbacks(onOpen: (_) {}),
          lit: const {},
          onQuery: (_) {},
          onNewEnrollment: null,
          onEnrollThis: null,
        ),
      ),
    );
    expect(find.text('La liste n’a pas pu être lue'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  group('page', () {
    late FirstEnrollmentHarness h;
    setUp(() => h = FirstEnrollmentHarness());
    tearDown(() => h.dispose());

    testWidgets('brouillons au téléphone : ni Excel ni PDF', (tester) async {
      await h.pump(
        tester,
        window: const Size(360, 2400),
        received: 328,
        query: const FirstEnrollmentQuery(list: FirstEnrollmentList.drafts),
      );
      expect(find.byType(EteeloExportButton), findsNothing);
    });

    testWidgets('Ctrl+F déplie la recherche repliée et donne le Nom', (
      tester,
    ) async {
      await h.pump(tester, window: const Size(360, 2400), received: 328);
      expect(h.controllers.lastNameFocus.hasFocus, isFalse);
      h.controllers.find();
      await tester.pumpAndSettle();
      expect(h.controllers.lastNameFocus.hasFocus, isTrue);
    });

    testWidgets('survol (maquette) : la ligne se teinte, son œil se remplit', (
      tester,
    ) async {
      await h.pump(tester, window: const Size(1440, 3000), received: 1200);
      final eye = find.byTooltip('Voir le dossier').hitTestable().first;
      Color? eyeFill() => tester
          .widget<IconButton>(
            find.ancestor(of: eye, matching: find.byType(IconButton)).first,
          )
          .style
          ?.backgroundColor
          ?.resolve({});
      final before = eyeFill();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(eye));
      await tester.pumpAndSettle();
      expect(eyeFill(), AppColors.bleuProfond);
      expect(before, isNot(AppColors.bleuProfond));
    });

    testWidgets('sans droit d’inscrire, toucher un brouillon n’ouvre rien', (
      tester,
    ) async {
      await h.pump(
        tester,
        window: const Size(1440, 3000),
        query: const FirstEnrollmentQuery(list: FirstEnrollmentList.drafts),
        rights: const FirstEnrollmentRights(
          canEnroll: false,
          canSuspend: false,
          canPrint: false,
          seesFees: true,
        ),
      );
      await tester.tap(find.textContaining('Brouillon').first);
      await tester.pump();
      expect(h.opened, isEmpty);
    });
  });

  test('U8 — le point Brouillons compte ceux que la liste montre', () async {
    final firstEnrollment = _MockFirstEnrollment();
    when(() => firstEnrollment.load('ay')).thenAnswer(
      (_) async => Right(
        FirstEnrollmentSnapshot(
          rows: [_row('d1', draft: true), _row('d2', draft: true), _row('c')],
        ),
      ),
    );
    final repo = EnrollmentDashboardRepositoryImpl(
      api: _unusedApi(),
      cache: EnrollmentDashboardCacheDao(_MockDb()),
      currentUser: CurrentUserContext(),
      connectivity: _unusedConnectivity(),
      firstEnrollment: firstEnrollment,
    );
    expect(await repo.deviceDrafts('ay'), 2);
    when(
      () => firstEnrollment.load('ay'),
    ).thenAnswer((_) async => const Left(StorageFailure('db')));
    expect(await repo.deviceDrafts('ay'), 0);
  });
}

class _Api extends Mock implements EnrollmentDashboardApi {}

class _Connectivity extends Mock implements ConnectivityService {}

EnrollmentDashboardApi _unusedApi() => _Api();
ConnectivityService _unusedConnectivity() => _Connectivity();
