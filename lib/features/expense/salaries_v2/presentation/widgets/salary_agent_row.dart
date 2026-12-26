import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent de l'ordre (D3) : par où il est payé, où en est son règlement,
/// ce qui lui reste dû.
class SalaryAgentRow extends StatelessWidget {
  final SalaryOrder order;
  final SalaryAgent agent;

  /// Vient d'être payé : la ligne s'éclaire.
  final bool lit;

  /// `null` : le compte ne verse pas.
  final VoidCallback? onPay;
  final VoidCallback onOpen;

  const SalaryAgentRow({
    super.key,
    required this.order,
    required this.agent,
    required this.lit,
    required this.onPay,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EtFlash(
      flashId: lit ? '${agent.id}|${agent.paidInCents}' : null,
      tone: EtTone.ok,
      child: Material(
        color: AppColors.surfaceRaised,
        child: InkWell(
          onTap: onOpen,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: LayoutBuilder(
              builder: (context, box) =>
                  box.maxWidth < AppBreakpoints.dialogCompactMax
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: _who(l10n)),
                            const SizedBox(width: AppSpacing.sm),
                            _amount(l10n),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Row(
                          children: [
                            SalarySettlementPill(status: agent.status),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: _actions(l10n)),
                          ],
                        ),
                      ],
                    )
                  : Row(
                      children: [
                        Expanded(child: _who(l10n)),
                        const SizedBox(width: AppSpacing.sm),
                        SalarySettlementPill(status: agent.status),
                        const SizedBox(width: AppSpacing.md),
                        _amount(l10n),
                        const SizedBox(width: AppSpacing.md),
                        _actions(l10n),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _who(AppLocalizations l10n) {
    final last = agent.settlement.last;
    return Row(
      children: [
        SalaryAvatar(member: agent.member, id: agent.id),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                agent.name,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                ),
              ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  SalaryModePill(
                    mode: agent.mode,
                    label: SalaryLabels.channel(
                      l10n,
                      agent.mode,
                      operator: last?.operator ?? agent.profile.operator,
                      bankName: last?.bankName ?? agent.profile.bankName,
                    ),
                  ),
                  if (agent.prioritized && agent.remainingInCents > 0)
                    Text(
                      l10n.depSalPriorityArrear,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.feeStatusDue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _amount(AppLocalizations l10n) {
    String money(int cents) => MoneyFormat.format(Money(cents, agent.currency));
    final left = agent.remainingInCents;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          money(agent.netInCents),
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          !order.isValidated
              ? l10n.depSalNotDue
              : left == 0
              ? l10n.depSalSettledOne
              : l10n.depSalLeft(money(left)),
          style: AppTypography.labelSmall.copyWith(
            color: order.isValidated && left > 0
                ? AppColors.feeStatusPartialInk
                : AppColors.textMutedAa,
          ),
        ),
      ],
    );
  }

  Widget _actions(AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.end,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.xs,
    children: [
      if (!order.isValidated)
        Text(
          l10n.depSalAfterValidation,
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textMutedAa,
          ),
        )
      else if (agent.remainingInCents > 0 && onPay != null)
        ExpensePillButton.row(
          primary: true,
          squared: true,
          label: l10n.depSalPay,
          icon: SalaryLabels.modeIcon(agent.mode),
          onPressed: onPay,
        ),
      ExpenseRowButton(
        face: AppDimensions.depRowButton,
        icon: Icons.visibility_outlined,
        color: AppColors.bleuArdoise,
        fill: AppColors.depFilterOn,
        tooltip: l10n.depSalOpenAgent,
        onPressed: onOpen,
      ),
    ],
  );
}
