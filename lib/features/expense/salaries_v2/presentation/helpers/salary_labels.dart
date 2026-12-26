import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les libellés et montants des Dépenses salariales, en un seul endroit.
abstract final class SalaryLabels {
  /// Les devises d'un tas, le dollar d'abord ; vides et zéros écartés, un
  /// zéro en dollars s'il ne reste rien.
  static List<(int, String)> parts(Map<String, int> sums) {
    final kept = [
      for (final e in sums.entries)
        if (e.value != 0) (e.value, e.key),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return kept.isEmpty ? const [(0, 'USD')] : kept;
  }

  static String amounts(Map<String, int> sums) => [
    for (final (cents, currency) in parts(sums))
      MoneyFormat.format(Money(cents, currency)),
  ].join(' + ');

  static List<ExpenseTileFigure> figures(Map<String, int> sums) => [
    for (final (cents, currency) in parts(sums))
      ExpenseTileFigure(cents, (v) => MoneyFormat.format(Money(v, currency))),
  ];

  static String month(BuildContext context, String month) {
    final text = PayrollLabels.month(context, month);
    return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  static String orderStatus(AppLocalizations l10n, SalaryOrderStatus status) =>
      switch (status) {
        SalaryOrderStatus.awaitingHr => l10n.depSalStatusAwaiting,
        SalaryOrderStatus.toPay => l10n.depSalToPay,
        SalaryOrderStatus.ongoing => l10n.depSalStatusOngoing,
        SalaryOrderStatus.paid => l10n.depSalStatusPaid,
      };

  /// « Orange Money · +243… », « TMB », « Espèces ».
  static String channel(
    AppLocalizations l10n,
    PayoutMode mode, {
    MobileMoneyOperator? operator,
    String? bankName,
  }) => switch (mode) {
    PayoutMode.mobileMoney when operator != null => PayrollLabels.operator(
      l10n,
      operator,
    ),
    PayoutMode.bank when (bankName ?? '').trim().isNotEmpty => bankName!.trim(),
    _ => PayrollLabels.mode(l10n, mode),
  };

  static String flowTitle(
    BuildContext context,
    AppLocalizations l10n,
    SalaryFlow flow,
  ) => switch (flow.advance) {
    final advance? => l10n.depSalFlowAdvance(
      (advance.reasonDetail ?? '').trim().isEmpty
          ? PayrollLabels.reason(l10n, advance.reason)
          : advance.reasonDetail!.trim(),
    ),
    null => l10n.depSalFlowSalary(
      PayrollLabels.month(context, flow.disbursement!.month),
    ),
  };

  /// Ce qui prouve la sortie : la signature en caisse, sinon la référence.
  static String proof(AppLocalizations l10n, SalaryFlow flow) {
    if (flow.mode == PayoutMode.cash) {
      return flow.kind == SalaryFlowKind.advance
          ? l10n.depSalProofCashAdvance
          : l10n.depSalProofCashSalary;
    }
    final reference = flow.disbursement?.reference?.trim() ?? '';
    return reference.isEmpty
        ? l10n.depSalProofOutside
        : l10n.depSalReference(reference);
  }

  static Color modeInk(PayoutMode mode) => switch (mode) {
    PayoutMode.cash => AppColors.terreCuite,
    PayoutMode.mobileMoney => AppColors.depMobileMoney,
    PayoutMode.bank => AppColors.feeStatusPaid,
  };

  static Color modeSoft(PayoutMode mode) => switch (mode) {
    PayoutMode.cash => AppColors.terreCuiteSoft,
    PayoutMode.mobileMoney => AppColors.depFilterOn,
    PayoutMode.bank => AppColors.feeStatusPaidSoft,
  };

  static IconData modeIcon(PayoutMode mode) => PayrollPayoutProof.iconOf(mode);
}
