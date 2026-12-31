import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';

/// Un agent à payer, et comment : le mode prévu, ses coordonnées, et la preuve
/// que l'argent lui a été remis.
class PayrollPayoutRow extends Equatable {
  final String staffMemberId;
  final int amountInCents;
  final PayoutMode mode;
  final MobileMoneyOperator? operator;
  final String phone;
  final String bankName;
  final String bankAccount;

  /// Sa référence à lui, quand il n'y en a pas de commune.
  final String reference;

  /// A signé (espèces), ou a été payé (mobile money, virement).
  final bool checked;

  const PayrollPayoutRow({
    required this.staffMemberId,
    required this.amountInCents,
    required this.mode,
    this.operator,
    this.phone = '',
    this.bankName = '',
    this.bankAccount = '',
    this.reference = '',
    this.checked = false,
  });

  /// Le mode prévu, sinon celui du profil ; les coordonnées du profil, sinon
  /// celles du dernier versement — jamais l'opérateur de l'un avec le numéro
  /// de l'autre.
  factory PayrollPayoutRow.of(
    PayrollSnapshot snapshot, {
    required String staffMemberId,
    required int amountInCents,
    PayoutMode? plannedMode,
  }) {
    final wanted = staffMemberId.toLowerCase();
    final profile =
        snapshot.profiles[staffMemberId] ??
        StaffPayProfile.empty(staffMemberId);
    final last = snapshot.disbursements
        .where((d) => d.isLive && d.staffMemberId.toLowerCase() == wanted)
        .fold<PayrollDisbursement?>(
          null,
          (best, d) =>
              best == null || d.paidAt.compareTo(best.paidAt) > 0 ? d : best,
        );
    final mobile = profile.operator != null && profile.payoutPhone != null;
    final bank = profile.bankName != null;
    return PayrollPayoutRow(
      staffMemberId: staffMemberId,
      amountInCents: amountInCents,
      mode: plannedMode ?? modeOf(snapshot, staffMemberId),
      operator: mobile ? profile.operator : last?.operator,
      phone: (mobile ? profile.payoutPhone : last?.payoutPhone) ?? '',
      bankName: (bank ? profile.bankName : last?.bankName) ?? '',
      bankAccount: (bank ? profile.bankAccount : last?.bankAccount) ?? '',
    );
  }

  /// Par où un agent est payé d'habitude.
  static PayoutMode modeOf(PayrollSnapshot snapshot, String staffMemberId) =>
      snapshot.profiles[staffMemberId]?.preferredMode ?? PayoutMode.cash;

  PayrollPayoutRow copyWith({
    int? amountInCents,
    PayoutMode? mode,
    MobileMoneyOperator? operator,
    String? phone,
    String? bankName,
    String? bankAccount,
    String? reference,
    bool? checked,
  }) => PayrollPayoutRow(
    staffMemberId: staffMemberId,
    amountInCents: amountInCents ?? this.amountInCents,
    mode: mode ?? this.mode,
    operator: operator ?? this.operator,
    phone: phone ?? this.phone,
    bankName: bankName ?? this.bankName,
    bankAccount: bankAccount ?? this.bankAccount,
    reference: reference ?? this.reference,
    checked: checked ?? this.checked,
  );

  @override
  List<Object?> get props => [
    staffMemberId,
    amountInCents,
    mode,
    operator,
    phone,
    bankName,
    bankAccount,
    reference,
    checked,
  ];
}

/// L'enregistrement des versements d'un paiement, mode par mode : une signature
/// par agent en espèces ; ailleurs, une référence commune ou une par agent.
class PayrollPayoutPlan extends Equatable {
  final List<PayrollPayoutRow> rows;

  /// La référence commune d'un mode ; absente : chacun la sienne.
  final Map<PayoutMode, String> commonReferences;

  const PayrollPayoutPlan({
    required this.rows,
    this.commonReferences = const {
      PayoutMode.mobileMoney: '',
      PayoutMode.bank: '',
    },
  });

  List<PayoutMode> get modes => [
    for (final mode in PayoutMode.values)
      if (rows.any((row) => row.mode == mode)) mode,
  ];

  List<PayrollPayoutRow> of(PayoutMode mode) => [
    for (final row in rows)
      if (row.mode == mode) row,
  ];

  bool isCommon(PayoutMode mode) => commonReferences.containsKey(mode);

  /// [batchId] : l'envoi groupé, quand la référence est commune.
  PayrollPayout payoutOf(
    PayrollPayoutRow row, {
    String? paidAt,
    String? batchId,
  }) => PayrollPayout(
    batchId: row.mode == PayoutMode.cash ? null : batchId,
    mode: row.mode,
    operator: row.operator,
    payoutPhone: row.phone,
    reference: commonReferences[row.mode] ?? row.reference,
    bankName: row.bankName,
    bankAccount: row.bankAccount,
    signedRegister: row.mode == PayoutMode.cash && row.checked,
    paidAt: paidAt,
  );

  /// Ce qui manque à cet agent ; `null` : prêt.
  PayrollPaymentRule? ruleOf(PayrollPayoutRow row) =>
      PayrollPaymentChecks.payoutRule(payoutOf(row));

  /// Les coordonnées manquent, avant même la preuve.
  bool isIncomplete(PayrollPayoutRow row) => switch (ruleOf(row)) {
    PayrollPaymentRule.mobileDetailsRequired ||
    PayrollPaymentRule.bankDetailsRequired => true,
    _ => false,
  };

  List<PayrollPayoutRow> get checked => [
    for (final row in rows)
      if (row.checked) row,
  ];

  /// Le premier manque parmi les agents cochés ; `null` : tout peut partir.
  PayrollPaymentRule? get blocker {
    for (final row in checked) {
      final rule = ruleOf(row);
      if (rule != null) return rule;
    }
    return null;
  }

  bool get canSave => checked.isNotEmpty && blocker == null;

  int get checkedInCents =>
      checked.fold(0, (sum, row) => sum + row.amountInCents);

  /// Tous les agents sont payés et prouvés : ce que demande une déclaration
  /// « déjà payés ».
  bool get isComplete =>
      rows.isNotEmpty && checked.length == rows.length && blocker == null;

  Map<PayoutMode, int> get needs => {
    for (final mode in modes)
      mode: of(mode).fold(0, (sum, row) => sum + row.amountInCents),
  };

  PayrollPayoutPlan update(PayrollPayoutRow row) => PayrollPayoutPlan(
    commonReferences: commonReferences,
    rows: [
      for (final other in rows)
        other.staffMemberId == row.staffMemberId ? row : other,
    ],
  );

  PayrollPayoutPlan checkAll(PayoutMode mode, bool checked) =>
      PayrollPayoutPlan(
        commonReferences: commonReferences,
        rows: [
          for (final row in rows)
            row.mode == mode && !isIncomplete(row)
                ? row.copyWith(checked: checked)
                : row,
        ],
      );

  /// Le même enregistrement sur d'autres montants : un agent gardé dans le
  /// même mode garde ses coordonnées et sa preuve.
  PayrollPayoutPlan aligned(
    PayrollSnapshot snapshot,
    Iterable<({String staffMemberId, int amountInCents, PayoutMode mode})>
    wanted,
  ) => PayrollPayoutPlan(
    commonReferences: commonReferences,
    rows: [
      for (final (:staffMemberId, :amountInCents, :mode) in wanted)
        () {
          for (final row in rows) {
            if (row.staffMemberId == staffMemberId && row.mode == mode) {
              return row.copyWith(amountInCents: amountInCents);
            }
          }
          return PayrollPayoutRow.of(
            snapshot,
            staffMemberId: staffMemberId,
            amountInCents: amountInCents,
            plannedMode: mode,
          );
        }(),
    ],
  );

  /// [reference] `null` : chacun la sienne.
  PayrollPayoutPlan withCommon(PayoutMode mode, String? reference) =>
      PayrollPayoutPlan(
        rows: rows,
        commonReferences: {
          for (final entry in commonReferences.entries)
            if (entry.key != mode) entry.key: entry.value,
          mode: ?reference,
        },
      );

  @override
  List<Object?> get props => [rows, commonReferences];
}
