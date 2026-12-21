import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/enrollment_constants.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/domain/entities/authenticated_user.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/pages/first_enrollment_page.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import 'first_enrollment_fixtures.dart';
import 'first_enrollment_harness.dart';

class _MockAuthBloc extends Mock implements AuthBloc {}

/// Lire ses propres écritures (A8) : au retour du dossier ou de
/// l'assistant, la page relit la base locale — sinon le dossier qu'on
/// vient de finaliser garde son ancien état.
void main() {
  late FirstEnrollmentHarness h;
  late _MockAuthBloc auth;

  setUp(() {
    h = FirstEnrollmentHarness();
    when(
      () => h.load('ay'),
    ).thenAnswer((_) async => Right(FirstEnrollmentSnapshot(rows: demoRows())));
    GetIt.I.registerFactory<FirstEnrollmentListCubit>(
      () => FirstEnrollmentListCubit(
        h.load,
        schoolToday: () => DateTime(2026, 9, 5),
      ),
    );
    auth = _MockAuthBloc();
    when(() => auth.state).thenReturn(
      const AuthState(
        status: AuthStatus.authenticated,
        user: AuthenticatedUser(
          email: 'a@b.c',
          firstName: 'A',
          lastName: 'B',
          role: 'ADMIN',
          schoolId: 'school-1',
        ),
      ),
    );
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
  });

  tearDown(() async {
    await GetIt.I.reset();
    await h.dispose();
  });

  testWidgets('retour du dossier ⇒ la liste locale est relue', (tester) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/list',
      routes: [
        GoRoute(
          path: '/list',
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<AcademicYearContextBloc>.value(value: h.year),
              BlocProvider<AuthBloc>.value(value: auth),
            ],
            child: const FirstEnrollmentPage(),
          ),
        ),
        GoRoute(
          path: '${EnrollmentConstants.enrollmentDetailRoute}/:id',
          builder: (_, _) => const Scaffold(body: Text('DOSSIER')),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    verify(() => h.load('ay')).called(1);

    await tester.tap(find.byIcon(Icons.visibility_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('DOSSIER'), findsOneWidget);

    router.pop();
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    verify(() => h.load('ay')).called(1);
  });

  testWidgets('I19 : arrivée après une inscription ⇒ message une fois', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final launch = EnrollmentListLaunch()
      ..requestFirstEnrollmentArrival(
        const FirstEnrollmentArrival(levelName: '1ère maternelle'),
      );
    GetIt.I.registerSingleton<EnrollmentListLaunch>(launch);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AcademicYearContextBloc>.value(value: h.year),
            BlocProvider<AuthBloc>.value(value: auth),
          ],
          child: const FirstEnrollmentPage(),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    expect(
      find.text('Classe 1ère maternelle affichée, triée par nom.'),
      findsOneWidget,
    );
    expect(launch.takeFirstEnrollmentArrival(), isNull);
  });
}
