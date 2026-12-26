import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bars_chart.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_cumulative_chart.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une devise : son décaissé, sa tendance et son graphique.
class ExpenseTrendCard extends StatelessWidget {
  final ExpenseOverview overview;
  final ExpenseOverviewCurrency block;
  final bool isYear;
  final bool cumulative;
  final void Function(
    ExpenseDateRange days,
    ExpenseOverviewCurrency block,
    bool salaries,
  )
  onBucket;

  const ExpenseTrendCard({
    super.key,
    required this.overview,
    required this.block,
    required this.isYear,
    required this.cumulative,
    required this.onBucket,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = block.currency;
    final ink = FinDashLook.ink(currency);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [FinDashLook.wash(currency), AppColors.surfaceRaised],
          stops: const [0, 0.45],
        ),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: FinDashLook.washBorder(currency)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.depTdbCardPad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  ExpenseOverviewLabels.title(l10n, currency),
                  style: AppTypography.depTdbTitle.copyWith(
                    fontSize: 13.5,
                    color: ink,
                  ),
                ),
                EtCountUp(
                  value: block.disbursed.amount,
                  format: (v) =>
                      ExpenseRegisterLabels.amount(v.round(), currency),
                  style: AppTypography.depTdbFigure.copyWith(
                    color: AppColors.financeInk,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Text(l10n.depTdbOut, style: muted),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            _trend(l10n, muted),
            const SizedBox(height: AppSpacing.sm),
            if (cumulative)
              ExpenseCumulativeChart(
                block: block,
                schoolYear: overview.context.schoolYear,
                ink: ink,
                today: overview.today,
              )
            else
              ExpenseBarsChart(
                overview: overview,
                block: block,
                ink: ink,
                onBucket: onBucket,
              ),
            const SizedBox(height: AppSpacing.sm),
            _legend(l10n, ink),
          ],
        ),
      ),
    );
  }

  String _previous(AppLocalizations l10n) =>
      ExpenseOverviewLabels.previousLabel(l10n, overview.context.schoolYear);

  Widget _trend(AppLocalizations l10n, TextStyle muted) {
    final percent = block.trend.percent;
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.tight,
      runSpacing: AppSpacing.xs,
      children: [
        Text(l10n.depTdbRunning, style: muted),
        if (percent == null)
          Text(l10n.depTdbNothingToCompare, style: muted)
        else ...[
          _TrendPill(percent: percent),
          Text(
            isYear ? l10n.depTdbVsYear(_previous(l10n)) : l10n.depTdbVsPeriod,
            style: muted,
          ),
        ],
      ],
    );
  }

  Widget _legend(AppLocalizations l10n, Color ink) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.xs,
    children: [
      _Key(
        label: cumulative ? overview.context.schoolYear : l10n.depTdbTileOut,
        color: ink,
      ),
      if (!cumulative && block.committed > 0)
        _Key(
          label: l10n.depTdbLegendCommittedPeriod(
            ExpenseRegisterLabels.amount(block.committed, block.currency),
          ),
          color: AppColors.orDoux,
        ),
      if (block.hasPreviousYear)
        _Key(label: _previous(l10n), color: AppColors.textMuted, line: true),
    ],
  );
}

/// Les teintes de la maquette : vert en hausse, rouge en baisse, comme les
/// autres tableaux de bord ; la flèche et le signe le disent aussi.
class _TrendPill extends StatelessWidget {
  final int percent;

  const _TrendPill({required this.percent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, soft) = percent < 0
        ? (AppColors.finDashCancel, AppColors.finDashCancelSoft)
        : (AppColors.finDashPaidInk, AppColors.finDashPaidFill);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            percent > 0
                ? Icons.trending_up_rounded
                : percent < 0
                ? Icons.trending_down_rounded
                : Icons.trending_flat_rounded,
            size: AppDimensions.detailMiniIconSize,
            color: ink,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            ExpenseOverviewLabels.signed(l10n, percent),
            style: AppTypography.labelSmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final Color color;

  /// Un contour pointillé, comme la barre qu'il nomme.
  final bool line;

  const _Key({required this.label, required this.color, this.line = false});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: AppDimensions.finDashDot,
        height: AppDimensions.finDashDot,
        child: line
            ? CustomPaint(
                painter: DashedRRectPainter(
                  color: color,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.depTdbBarRadius),
                  ),
                  strokeWidth: 1,
                  dash: 2,
                  gap: 2,
                ),
              )
            : DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.depTdbBarRadius),
                  ),
                ),
              ),
      ),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.financeInk),
        ),
      ),
    ],
  );
}
