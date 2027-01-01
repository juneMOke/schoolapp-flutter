import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les compteurs-filtres (R4) : différés compris, la somme des restes est le
/// reste de l'ordre.
class SalaryOrderCounters extends StatelessWidget {
  final SalaryOrder order;
  final PayrollSettlementStatus? selected;
  final ValueChanged<PayrollSettlementStatus> onSelected;

  const SalaryOrderCounters({
    super.key,
    required this.order,
    required this.selected,
    required this.onSelected,
  });

  static const statuses = [
    PayrollSettlementStatus.unpaid,
    PayrollSettlementStatus.partial,
    PayrollSettlementStatus.deferred,
    PayrollSettlementStatus.settled,
  ];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= AppBreakpoints.dialogCompactMax ? 4 : 2;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < statuses.length; i += perRow) ...[
            if (i > 0) const SizedBox(height: AppSpacing.sm),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = i; j < i + perRow; j++) ...[
                    if (j > i) const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _counter(context, statuses[j])),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );

  Widget _counter(BuildContext context, PayrollSettlementStatus status) {
    final l10n = AppLocalizations.of(context)!;
    final agents = order.withStatus(status);
    final settled = status == PayrollSettlementStatus.settled;
    final sums = <String, int>{};
    for (final agent in agents) {
      sums[agent.currency] =
          (sums[agent.currency] ?? 0) +
          (settled ? agent.netInCents : agent.remainingInCents);
    }
    final tone = PayrollSettlementPill.toneOf(status);
    final active = selected == status;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? tone.soft : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(color: active ? tone.color : AppColors.border),
        ),
        child: InkWell(
          onTap: () => onSelected(status),
          borderRadius: AppRadius.brMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: AppSpacing.tight,
                          ),
                          child: Icon(
                            SalarySettlementPill.iconOf(status),
                            size: AppDimensions.depTileIcon,
                            color: tone.ink,
                          ),
                        ),
                      ),
                      TextSpan(
                        text: l10n.depSalCounter(switch (status) {
                          PayrollSettlementStatus.unpaid =>
                            l10n.depSalCounterUnpaid,
                          PayrollSettlementStatus.partial =>
                            l10n.depSalCounterPartial,
                          PayrollSettlementStatus.deferred =>
                            l10n.depSalCounterDeferred,
                          _ => l10n.depSalCounterSettled,
                        }, agents.length),
                      ),
                    ],
                  ),
                  style: AppTypography.depControl.copyWith(
                    fontSize: 12,
                    color: tone.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  SalaryLabels.amounts(sums),
                  style: AppTypography.depAction.copyWith(
                    fontSize: 16,
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  !order.isValidated
                      ? l10n.depSalNotDue
                      : settled
                      ? l10n.depSalNetSettled
                      : l10n.depSalLeftToPay,
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
