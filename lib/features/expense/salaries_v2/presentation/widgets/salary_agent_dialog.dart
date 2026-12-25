import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_advance_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/staff_pay_profile.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_tranches.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_agent_header.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_dialog_frame.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_pay_amount.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La fiche d'un agent, vue de la caisse : ce qu'il a reçu mois par mois, et
/// ses avances. Lecture seule, sauf « Verser ».
class SalaryAgentDialog extends StatelessWidget {
  final SalariesView view;
  final PayrollSnapshot snapshot;
  final String staffMemberId;

  /// Le mois de l'ordre d'où l'on vient ; `null` : depuis une avance.
  final String? month;

  /// `null` : rien à verser, ou le compte ne verse pas.
  final VoidCallback? onPay;

  const SalaryAgentDialog({
    super.key,
    required this.view,
    required this.snapshot,
    required this.staffMemberId,
    required this.month,
    required this.onPay,
  });

  SalaryAgent? _in(SalaryOrder order) {
    for (final agent in order.agents) {
      if (agent.id == staffMemberId) return agent;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final member = snapshot.member(staffMemberId);
    final order = month == null ? null : view.order(month!);
    final agent = order == null ? null : _in(order);
    final months = [
      for (final o in view.orders)
        if (o.isValidated)
          if (_in(o) case final a?) (o, a),
    ];
    final advances = [
      for (final a in view.advances)
        if (a.advance.staffMemberId == staffMemberId) a,
    ];
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return SalaryDialogFrame(
      maxWidth: AppDimensions.depAgentDialogWidth,
      eyebrow: l10n.depSalAgentEyebrow(
        (member?.jobTitle ?? '').trim().isEmpty
            ? l10n.expenseNoValue
            : member!.jobTitle!.trim(),
      ),
      title: member?.fullName ?? staffMemberId,
      headerBottom: SalaryAgentHeader(
        profile:
            snapshot.profiles[staffMemberId] ??
            StaffPayProfile.empty(staffMemberId),
        order: order,
        agent: agent,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExpenseSheetCard(
            icon: Icons.receipt_long_outlined,
            title: l10n.depSalAgentPayments,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (months.isEmpty)
                  Text(l10n.depSalAgentNoPayment, style: muted),
                for (final (i, (o, a)) in months.indexed) ...[
                  if (i > 0)
                    const Divider(
                      height: AppSpacing.md,
                      color: AppColors.border,
                    ),
                  _month(context, o, a),
                ],
              ],
            ),
          ),
          ExpenseSheetCard(
            icon: Icons.volunteer_activism_outlined,
            title: l10n.depSalAgentAdvances,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (advances.isEmpty)
                  Text(l10n.depSalAgentNoAdvance, style: muted),
                for (final advance in advances)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: SalaryAdvanceLine(flow: advance),
                  ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        EteeloButton.secondary(
          label: l10n.depSalClose,
          onPressed: () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
        if (onPay != null && agent != null && agent.remainingInCents > 0)
          EteeloButton.primary(
            label: l10n.depSalPayAmount(
              MoneyFormat.format(
                Money(
                  PayrollPayAmount.initialOf(agent.settlement),
                  agent.currency,
                ),
              ),
            ),
            icon: SalaryLabels.modeIcon(agent.mode),
            onPressed: onPay,
            fullWidth: false,
          ),
      ],
    );
  }

  Widget _month(BuildContext context, SalaryOrder order, SalaryAgent agent) {
    String money(int cents) => MoneyFormat.format(Money(cents, agent.currency));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    SalaryLabels.month(context, order.month),
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.financeInk,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                PayrollSettlementPill(status: agent.status),
              ],
            ),
            Text(
              '${money(agent.paidInCents)} / ${money(agent.netInCents)}',
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
              ),
            ),
          ],
        ),
        SalaryTranches(disbursements: agent.settlement.disbursements),
      ],
    );
  }
}
