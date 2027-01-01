import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_cash_balance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_deduction_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_documents.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payslip_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_circuit_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_deduction_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_settings_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_deduction_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_commands.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/pages/payroll_payments_page.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../../../helpers/capture_bench.dart';
import '../../domain/payments/payment_builders.dart';
import '../../payroll_builders.dart';

class MockPayments extends Mock implements PayrollPaymentRepository {}

class MockArrears extends Mock implements ManualArrearRepository {}

class MockPayrolls extends Mock implements PayrollRepository {}

class MockPayslips extends Mock implements PayslipRepository {}

class MockPaymentDocuments extends Mock implements PayrollPaymentDocuments {}

class MockReceipts extends Mock implements PayrollReceipts {}

class MockSignals extends Mock implements ResourceSyncSignals {}

class MockNetwork extends MockCubit<bool> implements NetworkStatusCubit {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _Balance implements ExpenseCashBalance {
  final Map<String, int> amounts;

  const _Balance(this.amounts);

  @override
  Future<int?> of(String currency) async => amounts[currency];
}

const econome = [Perm.hrPayRead, Perm.hrPayWrite, Perm.hrPayDeclare];
const direction = [
  Perm.hrPayRead,
  Perm.hrPayWrite,
  Perm.hrPayManage,
  Perm.hrPayDeclare,
];
const lecture = [Perm.hrPayRead];

/// Cinq agents, leurs contrats et leurs modes ; août est verrouillé.
const _people = [
  ('m-1', 'NGOYI', 'KABEYA', 'Marthe', 'Économe', 49550),
  ('m-2', 'NSIMBA', 'LUZOLO', 'Béatrice', 'Censeur', 39730),
  ('m-3', 'KASONGO', 'BANZA', 'Patrick', 'Enseignant', 35660),
  ('m-4', 'BOKELE', 'ENGAMBE', 'Josiane', 'Secrétaire', 29730),
  ('m-5', 'MBUYI', 'KALOMBO', 'Jean-Pierre', 'Préfet des études', 24800),
];

PayrollSnapshot demoSnapshot({
  List<PayrollDisbursementOf> paid = const [],
  Map<String, PayrollStatus> months = const {aug: PayrollStatus.validated},
  PayrollPaymentSettings settings = PayrollPaymentSettings.defaults,
  bool withContracts = false,
}) => snapshotOf(
  settings: settings,
  schoolYears: const [(start: '2025-09-01', end: '2027-07-02')],
  members: [
    for (final (id, last, middle, first, job, _) in _people)
      StaffMember(
        id: id,
        lastName: last,
        middleName: middle,
        firstName: first,
        category: StaffCategory.administrative,
        syncState: RecordSyncState.synced,
        jobTitle: job,
        staffNumber: 'ETL-AG-00${id.substring(2)}8',
      ),
  ],
  contracts: {
    for (final p in _people)
      p.$1: <StaffContract>[if (withContracts) contract(p.$1, amount: p.$6)],
  },
  months: months,
  nets: {for (final p in _people) p.$1: p.$6},
  disbursements: [
    for (final (staff, cents, payment, at) in paid)
      paidOut(staff, cents, paymentId: payment, at: at),
  ],
);

typedef PayrollDisbursementOf = (String, int, String?, String);

/// Les montants d'un paiement de tous les agents : dû, décidé, versé.
Map<String, (int, int, int)> demoAmounts({bool paid = false}) => {
  for (final p in _people)
    p.$1: (p.$6, p.$6 ~/ 100 * 100, paid ? p.$6 ~/ 100 * 100 : 0),
};

List<PayrollDisbursementOf> allPaid(String payment) => [
  for (final p in _people)
    (p.$1, p.$6 ~/ 100 * 100, payment, '2026-09-05T10:00:00Z'),
];

class PaymentsBench {
  final payments = MockPayments();
  final arrears = MockArrears();
  final payrolls = MockPayrolls();
  final payslips = MockPayslips();
  final documents = MockPaymentDocuments();
  final receipts = MockReceipts();
  final signals = MockSignals();
  final network = MockNetwork();

  PayrollSnapshot snapshot;
  PayrollPaymentBook book;
  final Map<String, int> cash;
  final DateTime now;

  /// Les retenues de l'école ; `null` : l'écran n'y touche pas.
  final PayrollDeductionRepository? deductions;

  PaymentsBench({
    PayrollSnapshot? snapshot,
    List<PayrollPayment> payments = const [],
    PayrollPaymentBook? book,
    this.cash = const {},
    bool online = true,
    DateTime? now,
    Failure? failure,
    this.deductions,
  }) : snapshot = snapshot ?? demoSnapshot(),
       book = book ?? PayrollPaymentBook(payments: payments),
       now = now ?? DateTime(2026, 9, 5, 10) {
    when(() => payrolls.load()).thenAnswer(
      (_) async => failure == null ? Right(this.snapshot) : Left(failure),
    );
    when(() => this.payments.load()).thenAnswer((_) async => Right(this.book));
    when(() => signals.watch(any())).thenReturn(() {});
    when(() => signals.pull()).thenAnswer((_) async {});
    when(() => signals.flush()).thenAnswer((_) async {});
    when(() => network.state).thenReturn(online);
    whenListen(network, const Stream<bool>.empty(), initialState: online);
    when(
      () => this.payments.recordGesture(any(), any()),
    ).thenAnswer((_) async => const Right('g-1'));
    when(
      () => this.payments.disburse(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => receipts.ofGesture(any()),
    ).thenAnswer((_) async => PayrollReceipt.accepted);
    when(
      () => documents.signatureSheet(any()),
    ).thenAnswer((_) async => Right(Uint8List(0)));
  }

  late final PayrollPaymentsCubit cubit = PayrollPaymentsCubit(
    load: LoadPayrollUseCase(payrolls),
    payments: LoadPayrollPaymentsUseCase(payments),
    signals: signals,
    balance: _Balance(cash),
    now: () => now,
    commands: PayrollPaymentCommands(
      save: SavePayrollPaymentDraftUseCase(payments),
      gesture: RecordPayrollPaymentGestureUseCase(payments),
      declare: DeclarePayrollPaymentUseCase(payments),
      disburse: DisbursePayrollPaymentUseCase(payments),
      reattach: ReattachPayrollDisbursementsUseCase(payments),
      addProof: AddPayrollPaymentProofUseCase(payments),
      openProof: OpenPayrollPaymentProofUseCase(payments),
      cancelManual: CancelManualArrearDisbursementUseCase(payments),
      cancel: CancelPayrollDisbursementUseCase(payrolls),
      sendArrear: SendManualArrearUseCase(arrears),
      receipts: receipts,
      documents: documents,
    ),
    month: PayrollCommands(
      variables: SavePayrollVariablesUseCase(payrolls),
      payoutPolicy: SavePayrollPayoutPolicyUseCase(payrolls),
      gesture: RecordPayrollGestureUseCase(payrolls),
      disburse: DisbursePayrollUseCase(payrolls),
      cancelDisbursement: CancelPayrollDisbursementUseCase(payrolls),
      grant: GrantSalaryAdvanceUseCase(payrolls),
      cancelAdvance: CancelSalaryAdvanceUseCase(payrolls),
      profile: SaveStaffPayProfileUseCase(payrolls),
      settings: SavePayrollSettingsUseCase(payrolls),
      share: RecordPayslipShareUseCase(payrolls),
      payslip: FetchPayslipUseCase(payslips),
      deductions: switch (deductions) {
        null => null,
        final repository => PayrollDeductionCommands(
          create: CreatePayrollDeductionTypeUseCase(repository),
          update: UpdatePayrollDeductionTypeUseCase(repository),
          move: MovePayrollDeductionTypeUseCase(repository),
          remove: RemovePayrollDeductionTypeUseCase(repository),
          entries: SavePayrollDeductionsUseCase(repository),
          dismiss: DismissPayrollDeductionUseCase(repository),
        ),
      },
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    List<Perm> permissions = econome,
    Size size = const Size(1280, 800),
    double textScale = 1,
    Widget child = const PayrollPaymentsScreen(),
  }) async {
    final auth = _MockAuthBloc();
    final state = AuthState(
      status: AuthStatus.authenticated,
      permissions: [for (final p in permissions) p.wire],
    );
    when(() => auth.state).thenReturn(state);
    whenListen(auth, const Stream<AuthState>.empty(), initialState: state);
    addTearDown(cubit.close);
    await CaptureBench.pump(
      tester,
      // Comme en vrai : les cubits de l'écran sont SOUS le navigateur, une
      // fenêtre qui les lit sans les recevoir casse aussi ici.
      MultiBlocProvider(
        providers: [
          BlocProvider<PayrollPaymentsCubit>.value(value: cubit),
          BlocProvider<NetworkStatusCubit>.value(value: network),
        ],
        child: Scaffold(body: TightTextTheme(child: child)),
      ),
      size: size,
      textScale: textScale,
      above: (app) => BlocProvider<AuthBloc>.value(value: auth, child: app),
    );
    await settle(tester);
  }

  static Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  static void registerFallbacks() {
    registerFallbackValue(
      const PayrollGestureInput(PayrollPaymentGestureKind.submit),
    );
    registerFallbackValue(paymentOf('fallback'));
    registerFallbackValue(
      const PayrollPaymentDraft(
        kind: PayrollPaymentKind.salaries,
        currency: 'USD',
        lines: [],
      ),
    );
    registerFallbackValue(
      const PayrollPaymentPayoutDraft(
        paymentId: '',
        staffMemberId: '',
        items: [],
        amounts: [],
        payout: PayrollPayout(mode: PayoutMode.cash),
        validationGestureIds: {},
      ),
    );
  }
}
