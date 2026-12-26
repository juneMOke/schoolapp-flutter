import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dashed_line.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_card_edge.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/fee_progress_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un ordre de paiement (R3) : le mois, le net, où en est le versement, et
/// par où l'argent passe.
class SalaryOrderCard extends StatelessWidget {
  final SalaryOrder order;
  final bool canPay;
  final VoidCallback onOpen;

  const SalaryOrderCard({
    super.key,
    required this.order,
    required this.canPay,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final edge = SalaryStatusPill.inkOf(order.status);
    return EtHoverLift(
      borderRadius: AppRadius.brCard,
      builder: (context, _) => CustomPaint(
        foregroundPainter: ExpenseCardEdge(
          color: edge,
          radius: AppRadius.brCard,
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: order.isValidated
                ? AppColors.surfaceRaised
                : AppColors.rtbGroupSurface,
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.border),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onOpen,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.gridGap,
                  AppSpacing.lg,
                  AppSpacing.gridGap,
                ),
                child: _content(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final small = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final currencies = [
      for (final (_, currency) in SalaryLabels.parts(order.net)) currency,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                SalaryLabels.month(context, order.month),
                style: AppTypography.serifTitle.copyWith(
                  color: AppColors.financeInk,
                  fontSize: 16,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SalaryStatusPill(status: order.status),
          ],
        ),
        Text(
          l10n.depSalOrderRef(order.reference, order.agents.length),
          style: small.copyWith(fontFamily: 'Roboto Mono'),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Les agents soldés se comptent une fois, pas une par devise.
        for (final (i, currency) in currencies.indexed)
          ..._currency(l10n, currency, small, counted: i == 0),
        if (order.priorityCount > 0)
          Text(
            l10n.depSalPriority(order.priorityCount),
            style: small.copyWith(
              color: AppColors.feeStatusDue,
              fontWeight: FontWeight.w600,
            ),
          ),
        const ExpenseDashedLine(),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (order.isOpen && canPay)
              ExpensePillButton.row(
                primary: true,
                squared: true,
                label: l10n.depSalPayOut,
                icon: Icons.payments_outlined,
                onPressed: onOpen,
              ),
            ExpenseRowButton(
              face: AppDimensions.depRowButton,
              icon: Icons.visibility_outlined,
              color: AppColors.bleuArdoise,
              fill: AppColors.depFilterOn,
              tooltip: l10n.depSalOpenOrder,
              onPressed: onOpen,
            ),
          ],
        ),
      ],
    );
  }

  List<Widget> _currency(
    AppLocalizations l10n,
    String currency,
    TextStyle small, {
    required bool counted,
  }) {
    String money(int cents) => MoneyFormat.format(Money(cents, currency));
    final left = order.remaining[currency] ?? 0;
    return [
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        children: [
          Text(
            money(order.net[currency] ?? 0),
            style: AppTypography.depTileFigure.copyWith(
              fontSize: 24,
              color: order.isValidated
                  ? AppColors.financeInk
                  : AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            order.isValidated ? l10n.depSalNetOrdered : l10n.depSalNetPreparing,
            style: small,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      if (order.isValidated) ...[
        Row(
          children: [
            Expanded(
              child: Text(
                counted
                    ? l10n.depSalSettledCount(
                        order.settledCount,
                        order.agents.length,
                      )
                    : '',
                style: small.copyWith(color: AppColors.financeInk),
              ),
            ),
            Text(
              left == 0 ? l10n.depSalAllPaid : l10n.depSalLeft(money(left)),
              style: small.copyWith(color: AppColors.financeInk),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        FeeProgressBar(
          progress: order.progressIn(currency),
          fill: left == 0 ? AppColors.feeStatusPaid : AppColors.orDoux,
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      SalaryShareBar(shares: order.sharesIn(currency)),
      const SizedBox(height: AppSpacing.sm),
    ];
  }
}
