import 'package:school_app_flutter/features/payroll/domain/entities/payroll_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_attendance_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

import '../../payroll_builders.dart';

const aug = '2026-08';

/// Un paiement ; [amounts] : par agent, le dû, le décidé et le versé.
PayrollPayment paymentOf(
  String id, {
  PayrollPaymentStatus status = PayrollPaymentStatus.submitted,
  Map<String, (int, int, int)> amounts = const {'m-1': (10000, 10000, 0)},
  PayrollPaymentKind kind = PayrollPaymentKind.salaries,
  String? month = aug,
  String currency = 'USD',
  PayrollReviewStatus? review,
  int? rank,
  String? reference,
  String at = '2026-09-05T09:00:00Z',
  Map<String, PayoutMode> modes = const {},
  List<PayrollPaymentGesture> gestures = const [],
  PayrollPaymentDeclaration? declaration,
  PayrollPaymentFlag? flag,
  List<PayrollPaymentProof> proofs = const [],
  String? rejectionReason,
  String? closeReason,
  int share = 100,
}) => PayrollPayment(
  id: id,
  reference: reference,
  kind: kind,
  month: kind == PayrollPaymentKind.salaries ? month : null,
  currency: currency,
  sharePercent: share,
  roundingStepInCents: 1,
  status: status,
  serverStatus: status,
  circuit: review == null
      ? PayrollCircuitKind.validation
      : PayrollCircuitKind.declaration,
  reviewStatus: review,
  trancheRank: rank,
  clientUpdatedAt: at,
  gestures: gestures,
  declaration: declaration,
  flag: flag,
  proofs: proofs,
  rejectionReason: rejectionReason,
  closeReason: closeReason,
  lines: [
    for (final MapEntry(:key, value: (due, amount, paid)) in amounts.entries)
      PayrollPaymentLine(
        staffMemberId: key,
        plannedMode: modes[key] ?? PayoutMode.cash,
        items: [
          PayrollPaymentItem(
            source: PayrollItemSource.payroll,
            key: month ?? aug,
            dueInCents: due,
            amountInCents: amount,
            paidInCents: paid,
          ),
        ],
      ),
  ],
);

PayrollDisbursement paidOut(
  String staff,
  int amount, {
  String? id,
  String month = aug,
  String? paymentId,
  String? batchId,
  String currency = 'USD',
  String at = '2026-08-28T10:00:00Z',
  PayoutMode mode = PayoutMode.cash,
}) => PayrollDisbursement(
  id: id ?? 'd-$staff-$amount-$at',
  month: month,
  staffMemberId: staff,
  validationGestureId: 'v-$month',
  amount: Money(amount, currency),
  mode: mode,
  paidAt: at,
  paymentId: paymentId,
  batchId: batchId,
  signedRegister: mode == PayoutMode.cash,
);

PayrollSnapshot snapshotOf({
  List<StaffMember> members = const [],
  Map<String, List<StaffContract>> contracts = const {},
  Map<String, StaffPayProfile> profiles = const {},
  Map<String, PayrollStatus> months = const {aug: PayrollStatus.validated},
  Map<String, int> nets = const {'m-1': 10000, 'm-2': 5000},
  List<PayrollDisbursement> disbursements = const [],
  PayrollPaymentSettings settings = PayrollPaymentSettings.defaults,
  List<PayrollSchoolYear> schoolYears = const [],
  Map<String, Map<PayrollShareChannel, String>> shareTraces = const {},
  Map<String, Map<String, List<PayrollDeductionEntry>>> deductions = const {},
  List<PayrollDeductionType> deductionTypes = const [],
  List<PayrollGesture> gestures = const [],
}) => PayrollSnapshot(
  members: members,
  contractsByMember: contracts,
  settings: PayrollSettings.defaults.copyWith(payments: settings),
  profiles: profiles,
  headers: {
    for (final entry in months.entries)
      entry.key: PayrollHeader(
        id: entry.key,
        month: entry.key,
        status: entry.value,
        validationGestureId: entry.value == PayrollStatus.validated
            ? 'v-${entry.key}'
            : null,
      ),
  },
  variables: const {},
  frozenLines: {
    for (final entry in months.entries)
      if (entry.value == PayrollStatus.validated)
        entry.key: <PayrollLine>[
          for (final net in nets.entries)
            frozenLine(net.key, entry.key, gross: net.value),
        ],
  },
  summaries: const {},
  gestures: gestures,
  deductions: deductions,
  deductionTypes: deductionTypes,
  advances: const [],
  disbursements: disbursements,
  schoolYears: schoolYears,
  shareTraces: shareTraces,
  hasEverSynced: true,
);
