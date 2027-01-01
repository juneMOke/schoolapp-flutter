import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_dashboard_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payslip_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_dashboard_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_dashboard_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_location.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../payroll_dashboard_samples.dart';

class MockDashboardRepository extends Mock
    implements PayrollDashboardRepository {}

class MockDashboardPayslips extends Mock implements PayslipRepository {}

class _MockPayrollRepository extends Mock implements PayrollRepository {}

class _MockSignals extends Mock implements StaffSyncSignals {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// Le tableau de bord sous un vrai routeur, sur des réponses inventées. Rend
/// de quoi vérifier ce qui part et où l'on va.
class DashboardHarness {
  final MockDashboardRepository repository = MockDashboardRepository();
  final MockDashboardPayslips payslips = MockDashboardPayslips();
  late final PayrollDashboardCubit cubit;
  late final PayrollDashboardAgentsCubit agents;
  late final GoRouter router;

  /// Ce que répond le serveur, par défaut : septembre en brouillon, août
  /// validé.
  Either<Failure, PayrollDashboard> Function(String month) answer = (month) =>
      Right(
        PayrollDashboardJson.fromJson(
          payrollDashboardSample(validated: month != '2026-09'),
        ),
      );

  /// L'adresse courante, chemin et requête.
  Uri get address => router.routerDelegate.currentConfiguration.uri;

  Widget build({
    List<Perm> permissions = const [
      Perm.hrPayRead,
      Perm.hrPayWrite,
      Perm.hrPayManage,
      Perm.hrAttendanceRead,
    ],
    PayrollSnapshot? snapshot,
    String query = '',
    Widget Function(Widget page)? frame,
  }) {
    registerFallbackValue(PayrollDashboardFilter.all);
    when(
      () => repository.read(
        any(),
        filter: any(named: 'filter'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((call) async => answer(call.positionalArguments[0] as String));
    final local = _MockPayrollRepository();
    when(
      () => local.load(),
    ).thenAnswer((_) async => Right(snapshot ?? payrollDashboardSnapshot()));
    final signals = _MockSignals();
    when(() => signals.flush()).thenAnswer((_) async {});
    cubit = PayrollDashboardCubit(
      read: GetPayrollDashboardUseCase(repository),
      documents: FetchPayslipUseCase(payslips),
      signals: signals,
      now: () => DateTime(2026, 9, 28, 10),
      debounce: Duration.zero,
    )..load();
    agents = PayrollDashboardAgentsCubit(
      load: LoadPayrollUseCase(local),
      share: RecordPayslipShareUseCase(local),
    )..load();
    addTearDown(cubit.close);
    addTearDown(agents.close);
    final auth = _MockAuthBloc();
    final state = AuthState(
      status: AuthStatus.authenticated,
      permissions: [for (final permission in permissions) permission.wire],
    );
    when(() => auth.state).thenReturn(state);
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    const page = PayrollDashboardLocation(child: PayrollDashboardScreen());
    router = GoRouter(
      initialLocation: '/home/paie-tableau-de-bord$query',
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          builder: (_, route) => Scaffold(
            body: route.pathParameters['subMenuId'] == 'paie-tableau-de-bord'
                ? frame?.call(page) ?? page
                : const SizedBox(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider.value(value: cubit),
        BlocProvider.value(value: agents),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }
}
