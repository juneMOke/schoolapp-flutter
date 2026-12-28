import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/repositories/school_calendar_repository.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/pages/school_calendar_page.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_skeleton.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_detail_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_view.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/states/school_calendar_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'calendar_2026_fixture.dart';

/// Une lecture locale retenue jusqu'à [gate].
class _Slow extends Calendar2026Repository {
  final gate = Completer<void>();

  @override
  Future<CalendarLibrary> library() async {
    await gate.future;
    return super.library();
  }
}

/// Une lecture locale qui échoue.
class _Broken extends Calendar2026Repository {
  @override
  Future<CalendarLibrary> library() async => throw StateError('base fermée');
}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  late SchoolCalendarCubit cubit;

  Future<GoRouter> open(
    WidgetTester tester,
    String location, {
    Calendar2026Repository? repository,
    bool settle = true,
    List<String>? permissions,
  }) async {
    tester.view
      ..physicalSize = const Size(1440, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GetIt.instance.registerFactory<SchoolCalendarCubit>(
      () => cubit = SchoolCalendarCubit(
        repository ?? Calendar2026Repository(twoRhythms: true),
        schoolToday: () => kToday,
      ),
    );
    addTearDown(GetIt.instance.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: '/calendrier',
          builder: (_, _) => const Scaffold(body: SchoolCalendarPage()),
        ),
      ],
    );
    addTearDown(router.dispose);
    Widget page = MaterialApp.router(
      theme: AppTheme.light,
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
    if (permissions != null) {
      final auth = _MockAuthBloc();
      whenListen(
        auth,
        const Stream<AuthState>.empty(),
        initialState: AuthState(
          status: AuthStatus.authenticated,
          permissions: permissions,
        ),
      );
      page = BlocProvider<AuthBloc>.value(value: auth, child: page);
    }
    await tester.pumpWidget(page);
    if (settle) await tester.pumpAndSettle();
    return router;
  }

  Map<String, String> query(GoRouter router) =>
      router.routerDelegate.currentConfiguration.uri.queryParameters;

  testWidgets('une adresse rouvre année, vue, mois, filtres et rythme (AN21)', (
    tester,
  ) async {
    await open(
      tester,
      '/calendrier?annee=2026-2027&vue=list&mois=2027-03'
      '&masquees=EXAM&source=national&rythme=TRIMESTER',
    );
    expect(find.byType(CalendarDetailView), findsOneWidget);
    expect(cubit.state.view, CalendarView.list);
    expect(cubit.state.month, DateTime.utc(2027, 3));
    expect(cubit.state.hiddenNatures, {CalendarNature.exam});
    expect(cubit.state.source, CalendarSourceFilter.national);
    expect(cubit.state.rhythmFor(cubit.state.openYear), PeriodRhythm.trimester);
  });

  testWidgets('le rythme choisi s’inscrit ; le retour ferme le calendrier', (
    tester,
  ) async {
    final router = await open(tester, '/calendrier?annee=2026-2027');
    await tester.tap(find.text('Trimestres'));
    await tester.pumpAndSettle();
    expect(query(router)['rythme'], PeriodRhythm.trimester.wire);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDetailView), findsNothing);
    expect(query(router).containsKey('annee'), isFalse);
  });

  testWidgets('brouillon par l’adresse, sans droit d’écriture : introuvable', (
    tester,
  ) async {
    final router = await open(
      tester,
      '/calendrier?annee=2026-2027',
      repository: Calendar2026Repository(published: false),
      permissions: const [],
    );
    expect(find.byType(CalendarDetailView), findsNothing);
    expect(find.byType(CalendarsListView), findsOneWidget);
    expect(find.text('Assemblée générale'), findsNothing);
    expect(query(router).containsKey('annee'), isFalse);
  });

  testWidgets('le même brouillon s’ouvre avec un droit d’écriture', (
    tester,
  ) async {
    await open(
      tester,
      '/calendrier?annee=2026-2027',
      repository: Calendar2026Repository(published: false),
      permissions: [Perm.calendarLifeWrite.wire],
    );
    expect(find.byType(CalendarDetailView), findsOneWidget);
  });

  testWidgets('pendant la lecture : le squelette', (tester) async {
    final repository = _Slow();
    await open(
      tester,
      '/calendrier?annee=2026-2027',
      repository: repository,
      settle: false,
    );
    await tester.pump();
    expect(find.byType(CalendarDetailSkeleton), findsOneWidget);
    repository.gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(CalendarDetailSkeleton), findsNothing);
  });

  testWidgets('lecture impossible : l’erreur en place, avec « Réessayer »', (
    tester,
  ) async {
    await open(tester, '/calendrier?annee=2026-2027', repository: _Broken());
    expect(find.byType(SchoolCalendarErrorState), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  for (final (failure, type, retry) in const [
    (NetworkFailure(), EteeloErrorType.network, true),
    (AuthFailure(), EteeloErrorType.unauthorized, false),
    (UnauthorizedFailure(), EteeloErrorType.forbidden, false),
    (ServerFailure(), EteeloErrorType.server, true),
  ]) {
    testWidgets('erreur ${type.name}', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: Scaffold(
            body: SchoolCalendarErrorState(failure: failure, onRetry: () {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<EteeloErrorResult>(find.byType(EteeloErrorResult)).type,
        type,
      );
      expect(find.text('Réessayer'), retry ? findsOneWidget : findsNothing);
    });
  }
}
