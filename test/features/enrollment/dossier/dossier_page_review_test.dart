import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/navigation/dossier_route.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/card/dossier_landmark_parts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_guardians_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_identity_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_guardians_read.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/detail/duplicate_student_remap_banner.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import 'dossier_edit_harness.dart';
import 'dossier_fixtures.dart';
import 'dossier_review_fixtures.dart';

/// Revue du dossier v2, page : retour à la liste (P1), garde du web (P4),
/// enregistrement sans changement (P7), `?section=` (P10), numéros
/// incomplets (P12), brouillon (P13), bandeau B1 (P14).
const _identity = 'Identité de l’élève';
const _detail = '${EnrollmentConstants.enrollmentDetailRoute}/:enrollmentId';

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find
        .descendant(
          of: find.byWidgetPredicate(
            (w) => w is EteeloTextInput && w.label == label,
          ),
          matching: find.byType(TextField),
        )
        .first,
    text,
  );
  await tester.pump();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await DossierEditHarness.settle(tester);
}

/// Le dossier dans un vrai routeur, [initial] d'abord.
Widget Function(Widget) _routed(GoRouter Function(Widget page) router) =>
    (page) => MaterialApp.router(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      routerConfig: router(page),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
    );

LocalParent _parent(String id, String phone, {bool primary = false}) =>
    LocalParent(
      id: id,
      firstName: 'Joseph',
      lastName: 'Ilunga',
      phoneNumber: phone,
      relationshipType: OfflineRelationshipType.father,
      primaryGuardian: primary,
    );

void main() {
  setUpAll(() => registerFallbackValue(const AcademicYearContextRequested()));

  testWidgets('P1 ouvrir, enregistrer, fermer une section : l’attente du '
      '`push` aboutit, l’adresse du navigateur porte `?section=`', (
    tester,
  ) async {
    final updates = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.navigation,
      (call) async {
        if (call.method == 'routeInformationUpdated') {
          updates.add('${(call.arguments as Map)['uri']}');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.navigation,
        null,
      ),
    );
    var returned = false;
    final h = DossierEditHarness(benoit());
    await h.pump(
      tester,
      host: _routed(
        (page) => GoRouter(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, _) => Scaffold(
                body: TextButton(
                  onPressed: () async {
                    await context.push(DossierRoute.location('e1'));
                    returned = true;
                  },
                  child: const Text('open'),
                ),
              ),
            ),
            GoRoute(path: _detail, builder: (_, _) => page),
          ],
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await DossierEditHarness.settle(tester);
    await h.tapEdit(tester, _identity);
    expect(updates.last, contains('section=identity'));
    await _type(tester, 'Lieu de naissance', 'Lubumbashi');
    await _tapText(tester, 'Enregistrer');
    expect(h.repo.saves, hasLength(1));
    expect(updates.last, isNot(contains('section=')));

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await DossierEditHarness.settle(tester);
    expect(returned, isTrue);
    await h.dispose(tester);
  });

  testWidgets('P4 la garde de sortie se relit dès la première frappe', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    final before = tester.widget(find.byType(RouteExitGuard));
    await _type(tester, 'Lieu de naissance', 'Lubumbashi');
    expect(h.edit.state.hasChanges, isTrue);
    expect(
      identical(tester.widget(find.byType(RouteExitGuard)), before),
      isFalse,
    );
    await h.dispose(tester);
  });

  testWidgets('P7 « Enregistrer » sans changement : fermé, sans message', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    await _tapText(tester, 'Enregistrer');
    expect(find.byType(DossierIdentityForm), findsNothing);
    expect(find.text('Section « identité » enregistrée.'), findsNothing);
    expect(h.repo.saves, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('P10 `?section=` défile jusqu’à la section avant de l’ouvrir', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(
      tester,
      window: const Size(1280, 720),
      initialSection: DossierSection.guardians,
    );
    final form = find.byType(DossierGuardiansForm);
    expect(form, findsOneWidget);
    expect(tester.getTopLeft(form).dy, lessThan(720));
    await h.dispose(tester);
  });

  testWidgets('P12 un numéro incomplet se lit sans « Appeler » et ne fait '
      'pas le tuteur principal', (tester) async {
    final h = DossierEditHarness(
      reshaped(benoit(), parents: [_parent('p-old', '+24381', primary: true)]),
    );
    await h.pump(tester);
    expect(find.byType(DossierCallButton), findsNothing);
    expect(find.byType(DossierCallSquare), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('P12 le principal joignable passe après un principal au '
      'numéro incomplet', (tester) async {
    final h = DossierEditHarness(
      reshaped(
        benoit(),
        parents: [
          _parent('p-old', '+24381', primary: true),
          _parent('p-ok', '+243823594368'),
        ],
      ),
    );
    await h.pump(tester);
    expect(find.byType(DossierCallButton), findsOneWidget);
    expect(find.byType(DossierCallSquare), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('P13 un brouillon à `?vue=dossier` reprend l’assistant', (
    tester,
  ) async {
    late GoRouter router;
    final h = DossierEditHarness(
      reshaped(benoit(), syncState: SyncState.draft),
    );
    await h.pump(
      tester,
      host: _routed(
        (page) => router = GoRouter(
          initialLocation: DossierRoute.location('e1'),
          routes: [
            GoRoute(path: _detail, builder: (_, _) => page),
            GoRoute(
              path: AppRoutesNames.premiereInscriptionAssistant,
              builder: (_, _) => const Text('assistant'),
            ),
          ],
        ),
      ),
    );
    expect(find.text('assistant'), findsOneWidget);
    expect(
      router.routeInformationProvider.value.uri.queryParameters['brouillon'],
      'e-benoit',
    );
    await h.dispose(tester);
  });

  testWidgets('P14 un nouveau refus serveur relit la sonde des doublons', (
    tester,
  ) async {
    final h = DossierEditHarness(reshaped(benoit(), syncError: 'R1'));
    await h.pump(tester);
    expect(
      tester.widget(find.byType(DuplicateStudentRemapBanner)).key,
      const ValueKey<String?>('R1'),
    );
    await h.dispose(tester);
  });
}
