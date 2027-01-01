import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_request.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../../../staff/staff_builders.dart';
import '../../payroll_builders.dart';

/// L'école de la maquette Paie v2 : quatorze agents, mai à août validés,
/// septembre en cours. Août a été versé à 60 % par décision.
abstract final class PayrollV2School {
  /// Nom, post-nom, prénom, fonction, contrat, net du mois.
  static const _staff = [
    ('MBUYI', 'KALOMBO', 'Jean-Pierre', 'Préfet des études', 26600),
    ('NSIMBA', 'LUZOLO', 'Béatrice', 'Censeur', 39730),
    ('KALALA', 'MUTOMBO', 'Didier', 'Enseignant de cours', 0),
    ('MAYALA', 'NZUZI', 'Ruth', 'Enseignant titulaire', 34800),
    ('LOKWA', 'BOSENGE', 'Fiston', 'Enseignant de cours', 0),
    ('NGOYI', 'KABEYA', 'Marthe', 'Économe', 47800),
    ('TSHIBANGU', 'MULUMBA', 'Serge', 'Enseignant de cours', 8410),
    ('MWAMBA', 'ILUNGA', 'Clarisse', 'Maître de maternelle', 27730),
    ('KIALA', 'MVUEMBA', 'Hervé', 'Enseignant de cours', 0),
    ('BOKELE', 'ENGAMBE', 'Josiane', 'Secrétaire', 29730),
    ('KASONGO', 'BANZA', 'Patrick', 'Enseignant titulaire', 35660),
    ('MPUTU', 'LELO', 'Gisèle', 'Surveillante', 12730),
  ];

  static const paymentSettings = PayrollPaymentSettings(
    declarationEnabled: true,
    approvalMethods: [PayrollChoice(code: 'WHATSAPP', label: 'Par WhatsApp')],
    flagReasons: [
      PayrollChoice(code: 'AMOUNT', label: "Montant différent de l'accord"),
      PayrollChoice(code: 'STAFF', label: 'Agent non convenu'),
    ],
    isServed: true,
  );

  static const months = ['2026-05', '2026-06', '2026-07', '2026-08'];

  static String id(int index) => 'm-$index';

  static StaffContractKind _kind(int index) => switch (index) {
    0 || 6 => StaffContractKind.conventionne,
    2 || 4 || 8 => StaffContractKind.vacataire,
    _ => StaffContractKind.permanent,
  };

  static PayrollLine _line(int index, String month) => PayrollLine(
    month: month,
    staffMemberId: id(index),
    contractKind: _kind(index),
    currency: 'USD',
    baseInCents: _staff[index].$5 + 200,
    grossInCents: _staff[index].$5 + 200,
    netInCents: _staff[index].$5,
    frozen: true,
  );

  static PayrollDisbursement _paid(int index, String month, int cents) =>
      PayrollDisbursement(
        id: 'd-$index-$month',
        month: month,
        staffMemberId: id(index),
        validationGestureId: 'g-$month',
        amount: Money(cents, 'USD'),
        mode: PayoutMode.cash,
        paidAt: '$month-28T09:00:00.000Z',
        signedRegister: true,
        paymentId: 'pay-$month',
      );

  /// Ce que reçoit l'agent [index] sur [month] : tout, sauf en août (60 %) et
  /// en juillet pour NSIMBA (100 $).
  static int _given(int index, String month) {
    final net = _staff[index].$5;
    if (month == '2026-07' && index == 1) return 10000;
    if (month != '2026-08') return net;
    return index == 9 ? net - 22595 : net * 60 ~/ 100;
  }

  static PayrollSnapshot snapshot({
    bool synced = true,
    Set<String> priorities = const {},
    PayrollPaymentSettings? payments,
  }) => PayrollSnapshot(
    members: [
      for (final (i, (last, middle, first, job, _)) in _staff.indexed)
        member(
          id(i),
          lastName: last,
          middleName: middle,
          firstName: first,
          jobTitle: job,
          staffNumber: 'ETL-AG-00${i + 13}',
        ),
    ],
    contractsByMember: {
      for (final (i, (_, _, _, _, net)) in _staff.indexed)
        id(i): [
          contract(
            id(i),
            kind: _kind(i),
            amount: net == 0 ? 600 : net + 200,
            bonus: _kind(i) == StaffContractKind.conventionne
                ? net + 200
                : null,
          ),
        ],
    },
    settings: PayrollSettings.defaults.copyWith(
      payments: payments ?? paymentSettings,
    ),
    profiles: {
      id(2): StaffPayProfile(
        staffMemberId: id(2),
        preferredMode: PayoutMode.mobileMoney,
        payoutPhone: '+243 82 440 1276',
      ),
    },
    headers: {
      for (final month in months)
        month: PayrollHeader(
          id: 'p-$month',
          month: month,
          status: PayrollStatus.validated,
          validationGestureId: 'g-$month',
        ),
    },
    variables: const {},
    frozenLines: {
      for (final month in months)
        month: [for (var i = 0; i < _staff.length; i++) _line(i, month)],
    },
    summaries: const {},
    gestures: const [],
    advances: [
      SalaryAdvance(
        id: 'a-1',
        staffMemberId: id(2),
        amount: const Money(6000, 'USD'),
        installments: 3,
        firstMonth: '2026-08',
        reason: SalaryAdvanceReason.medical,
        mode: PayoutMode.mobileMoney,
        grantedOn: '2026-08-12',
        expenseId: 'e-1',
      ),
      SalaryAdvance(
        id: 'a-2',
        staffMemberId: id(3),
        amount: const Money(10000, 'USD'),
        installments: 1,
        firstMonth: '2026-09',
        reason: SalaryAdvanceReason.schooling,
        mode: PayoutMode.cash,
        grantedOn: '2026-09-05',
        expenseId: 'e-2',
      ),
      SalaryAdvance(
        id: 'a-3',
        staffMemberId: id(5),
        amount: const Money(15000, 'USD'),
        installments: 3,
        firstMonth: '2026-05',
        reason: SalaryAdvanceReason.other,
        reasonDetail: 'Réparation toiture',
        mode: PayoutMode.cash,
        grantedOn: '2026-05-03',
        deductedInCents: 15000,
        balanceInCents: 0,
        expenseId: 'e-3',
      ),
    ],
    advanceRequests: [
      _request('e-1', 2, 6000, 3, ExpenseStatus.paid, 'DEP-AV-0001'),
      _request('e-2', 3, 10000, 1, ExpenseStatus.paid, 'DEP-AV-0002'),
      _request('e-3', 5, 15000, 3, ExpenseStatus.paid, 'DEP-AV-0004'),
      _request('e-6', 7, 8000, 1, ExpenseStatus.pending, 'DEP-AV-0006'),
      _request('e-7', 8, 18000, 3, ExpenseStatus.approved, 'DEP-AV-0007'),
      _request('e-8', 9, 25000, 2, ExpenseStatus.refused, 'DEP-AV-0008'),
    ],
    staffAdvanceTypeId: 't-adv',
    arrearsPriorities: priorities,
    disbursements: [
      for (final month in months)
        for (var i = 0; i < _staff.length; i++)
          if (_given(i, month) > 0) _paid(i, month, _given(i, month)),
    ],
    schoolYears: const [
      (start: '2025-09-01', end: '2026-07-02'),
      (start: '2026-09-01', end: '2027-07-02'),
    ],
    shareTraces: const {},
    hasEverSynced: synced,
  );

  static PayrollAdvanceRequest _request(
    String expenseId,
    int index,
    int cents,
    int installments,
    ExpenseStatus status,
    String number,
  ) => PayrollAdvanceRequest(
    expenseId: expenseId,
    number: number,
    block: ExpenseStaffAdvance(
      staffMemberId: id(index),
      kind: installments > 1
          ? ExpenseStaffAdvanceKind.loan
          : ExpenseStaffAdvanceKind.advance,
      installments: installments,
      reason: 'RENT',
    ),
    amount: Money(cents, 'USD'),
    status: status,
    fundingSource: ExpenseFundingSource.cash,
    decidedAt: status == ExpenseStatus.pending
        ? null
        : '2026-09-04T09:40:00.000Z',
    decidedByName: status == ExpenseStatus.pending ? null : 'MBUYI Jean-Pierre',
    decisionReason: status == ExpenseStatus.refused
        ? 'Une avance est déjà en cours'
        : null,
  );

  /// Le paiement d'août : 60 % du net de chacun, tout versé.
  static PayrollPayment august() => PayrollPayment(
    id: 'pay-2026-08',
    reference: 'PAI-202608-01',
    kind: PayrollPaymentKind.salaries,
    month: '2026-08',
    currency: 'USD',
    sharePercent: 60,
    roundingStepInCents: 1,
    status: PayrollPaymentStatus.paid,
    serverStatus: PayrollPaymentStatus.paid,
    clientUpdatedAt: '2026-08-27T09:00:00Z',
    lines: [
      for (final (i, (_, _, _, _, net)) in _staff.indexed)
        if (net > 0 && i != 9)
          PayrollPaymentLine(
            staffMemberId: id(i),
            items: [
              PayrollPaymentItem(
                source: PayrollItemSource.payroll,
                key: '2026-08',
                dueInCents: net,
                amountInCents: net * 60 ~/ 100,
                paidInCents: net * 60 ~/ 100,
              ),
            ],
          ),
    ],
  );

  /// Un paiement d'arriérés soumis qui réserve toute la dette de MPUTU.
  static PayrollPayment reserving() => PayrollPayment(
    id: 'pay-arr',
    reference: 'PAI-202609-01',
    kind: PayrollPaymentKind.arrears,
    currency: 'USD',
    sharePercent: 100,
    roundingStepInCents: 1,
    status: PayrollPaymentStatus.submitted,
    serverStatus: PayrollPaymentStatus.submitted,
    clientUpdatedAt: '2026-09-04T09:00:00Z',
    lines: [
      PayrollPaymentLine(
        staffMemberId: id(11),
        items: const [
          PayrollPaymentItem(
            source: PayrollItemSource.payroll,
            key: '2026-08',
            dueInCents: 5092,
            amountInCents: 5092,
          ),
        ],
      ),
    ],
  );

  static ManualArrear opening({
    ManualArrearStatus status = ManualArrearStatus.approved,
    PayrollReviewStatus? review = PayrollReviewStatus.conform,
    PayrollPaymentFlag? flag,
  }) => ManualArrear(
    id: 'arr-1',
    reference: 'ARR-202608-01',
    nature: ManualArrearNature.openingBalance,
    originMonth: '2025-06',
    currency: 'USD',
    amountPerStaffInCents: 12000,
    staffMemberIds: [id(2)],
    reason: "Solde de juin 2025 noté dans l'ancien registre",
    serverStatus: status,
    circuit: PayrollCircuitKind.declaration,
    reviewStatus: review,
    flag: flag,
    declaration: const PayrollPaymentDeclaration(
      approvalMethodCode: 'WHATSAPP',
      approvalMethodLabel: 'Par WhatsApp',
    ),
    proofs: const [
      PayrollPaymentProof(
        id: 'pr-1',
        contentType: 'application/pdf',
        sizeBytes: 1200,
        fileName: 'accord.pdf',
        addedAt: '2026-08-20T09:00:00Z',
      ),
    ],
    gestures: const [
      PayrollPaymentGesture(
        id: 'g-a',
        kind: PayrollPaymentGestureKind.declare,
        at: '2026-08-20T09:00:00Z',
        authorName: 'NGOYI Marthe',
      ),
    ],
    clientUpdatedAt: '2026-08-20T09:00:00Z',
  );

  static ManualArrear adjustment({
    ManualArrearStatus status = ManualArrearStatus.submitted,
    PayrollPaymentGesture? pending,
  }) => ManualArrear(
    id: 'arr-2',
    reference: 'ARR-202609-01',
    nature: ManualArrearNature.regularization,
    originMonth: '2026-07',
    currency: 'USD',
    amountPerStaffInCents: 3500,
    staffMemberIds: [id(0), id(3)],
    reason: "Prime de fin d'année scolaire oubliée en juillet",
    serverStatus: status,
    gestures: [
      const PayrollPaymentGesture(
        id: 'g-b',
        kind: PayrollPaymentGestureKind.submit,
        at: '2026-09-02T09:00:00Z',
        authorName: 'NGOYI Marthe',
      ),
      ?pending,
    ],
    clientUpdatedAt: '2026-09-02T09:00:00Z',
  );

  static PayrollPaymentBook book({
    List<ManualArrear>? manual,
    List<PayrollPayment> more = const [],
  }) => PayrollPaymentBook(
    payments: [august(), ...more],
    manualArrears: manual ?? [opening(), adjustment()],
  );
}
