import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/components/status/sync_status_state.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_repository.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/expense_write_use_cases.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/find_expense_use_case.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payslip_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_advance_request_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_arrears_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_circuit_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/book/payroll_book_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_sync_signals.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../../../../helpers/capture_bench.dart';

class MockPayrolls extends Mock implements PayrollRepository {}

class MockPayments extends Mock implements PayrollPaymentRepository {}

class MockArrears extends Mock implements ManualArrearRepository {}

class MockReceipts extends Mock implements PayrollReceipts {}

class MockPayslips extends Mock implements PayslipRepository {}

class _Signals extends Mock implements StaffSyncSignals {}

class _Auth extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _Sync extends MockCubit<SyncStatusState> implements SyncStatusCubit {}

/// Le compte d'économe, et celui de la direction.
const bursar = [Perm.hrPayRead, Perm.hrPayWrite, Perm.hrPayDeclare];
const management = [
  Perm.hrPayRead,
  Perm.hrPayWrite,
  Perm.hrPayManage,
  Perm.hrPayDeclare,
];
const reader = [Perm.hrPayRead];

class PayrollV2Bench {
  final payrolls = MockPayrolls();
  final payments = MockPayments();
  final arrears = MockArrears();
  final receipts = MockReceipts();
  final payslips = MockPayslips();
  late final GoRouter router;
  late final PayrollCubit cubit;

  /// Le livre servi à chaque lecture : un geste accepté peut le changer.
  Either<Failure, PayrollPaymentBook> book;
  Either<Failure, PayrollSnapshot> snapshot;

  PayrollV2Bench({required this.snapshot, required this.book});

  String get location =>
      router.routerDelegate.currentConfiguration.uri.toString();

  /// Monte [child] à l'adresse `/home/{subMenuId}`, sous un vrai routeur : un
  /// lien vers un autre écran se lit dans [location].
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    required String subMenuId,
    String query = '',
    List<Perm> permissions = bursar,
    bool online = true,
    DateTime? now,
    ExpenseRepository? expenses,
    bool settle = true,
  }) async {
    await tester.runAsync(CaptureBench.loadFonts);
    when(() => payrolls.load()).thenAnswer((_) async => snapshot);
    when(() => payments.load()).thenAnswer((_) async => book);
    final signals = _Signals();
    when(() => signals.watch(any())).thenReturn(() {});
    when(signals.pull).thenAnswer((_) async {});
    when(signals.flush).thenAnswer((_) async {});
    cubit = PayrollCubit(
      load: LoadPayrollUseCase(payrolls),
      signals: signals,
      commands: PayrollCommands(
        variables: SavePayrollVariablesUseCase(payrolls),
        payoutPolicy: SavePayrollPayoutPolicyUseCase(payrolls),
        payArrears: PayPayrollArrearsUseCase(payrolls),
        priority: SetPayrollArrearsPriorityUseCase(payrolls),
        decide: expenses == null
            ? null
            : DecideSalaryAdvanceUseCase(
                FindExpenseUseCase(expenses),
                ApplyExpenseGestureUseCase(expenses),
              ),
        gesture: RecordPayrollGestureUseCase(payrolls),
        disburse: DisbursePayrollUseCase(payrolls),
        cancelDisbursement: CancelPayrollDisbursementUseCase(payrolls),
        grant: GrantSalaryAdvanceUseCase(payrolls),
        cancelAdvance: CancelSalaryAdvanceUseCase(payrolls),
        profile: SaveStaffPayProfileUseCase(payrolls),
        settings: SavePayrollSettingsUseCase(payrolls),
        share: RecordPayslipShareUseCase(payrolls),
        payslip: FetchPayslipUseCase(payslips),
      ),
      now: () => now ?? DateTime(2026, 9, 5, 10),
    );
    addTearDown(cubit.close);
    final auth = _Auth();
    final state = AuthState(
      status: AuthStatus.authenticated,
      permissions: [for (final p in permissions) p.wire],
    );
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    final sync = _Sync();
    whenListen(
      sync,
      const Stream<SyncStatusState>.empty(),
      initialState: SyncStatusState(
        status: online ? SyncStatus.synced : SyncStatus.offline,
      ),
    );
    router = GoRouter(
      initialLocation: '${AppRoutesNames.homeSubMenuPath(subMenuId)}$query',
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          builder: (_, state) => Scaffold(
            body: state.pathParameters['subMenuId'] == subMenuId
                ? child
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('capture'),
        child: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: auth),
            BlocProvider<SyncStatusCubit>.value(value: sync),
            BlocProvider<PayrollCubit>.value(value: cubit..load()),
            BlocProvider<PayrollBookCubit>(
              create: (_) => PayrollBookCubit(
                load: LoadPayrollPaymentsUseCase(payments),
                gesture: RecordManualArrearGestureUseCase(arrears),
                proof: OpenManualArrearProofUseCase(arrears),
                receipts: receipts,
              ),
            ),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      ),
    );
    if (settle) await tester.pumpAndSettle();
  }
}

/// Un rendu de l'écran entier, avec les vraies polices, pour le comparer à sa
/// maquette (`--dart-define=CAPTURES=<dossier>`).
void captureAt(
  String name,
  List<(Size, double)> formats,
  Future<void> Function(WidgetTester tester) body,
) {
  for (final (size, scale) in formats) {
    testWidgets('capture $name ${size.width.toInt()} ×$scale', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await body(tester);
      await tester.pumpAndSettle();
      final suffix = scale == 1 ? '' : '-x13';
      await CaptureBench.shoot(tester, '$name-${size.width.toInt()}$suffix');
      expect(tester.takeException(), isNull);
    }, skip: captureFolder.isEmpty);
  }
}
