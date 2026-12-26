import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_trend_card.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_bucket_range.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : un graphique par devise, jamais sur la même échelle.
class ExpenseEvolutionPanel extends StatelessWidget {
  final ExpenseOverview overview;
  final double width;

  /// L'année entière : barres mensuelles, année précédente, « Cumulé ».
  final bool isYear;
  final bool cumulative;
  final ValueChanged<bool> onCumulative;
  final void Function(
    ExpenseDateRange days,
    ExpenseOverviewCurrency block,
    bool salaries,
  )
  onBucket;

  const ExpenseEvolutionPanel({
    super.key,
    required this.overview,
    required this.width,
    required this.isYear,
    required this.cumulative,
    required this.onCumulative,
    required this.onBucket,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cumul = isYear && cumulative;
    final series = overview.currencies.firstOrNull?.series ?? const [];
    final weekly =
        series.length > 1 &&
        !ExpenseBucketRange.isMonth(series.first) &&
        ExpenseBucketRange.start(
              series[1],
            ).difference(ExpenseBucketRange.start(series.first)).inDays >
            1;
    final note = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return ExpenseOverviewPanel(
      icon: Icons.trending_up_rounded,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.finDashPointRedSoft,
      title: l10n.depTdbEvolution,
      subtitle: cumul
          ? l10n.depTdbEvolutionCumul
          : isYear
          ? l10n.depTdbEvolutionYear
          : weekly
          ? l10n.depTdbEvolutionWeeks
          : l10n.depTdbEvolutionDays,
      action: isYear
          ? ExpenseSlidingTabs<bool>(
              selected: cumulative,
              onSelected: onCumulative,
              tabs: [
                ExpenseSlidingTab(value: false, label: l10n.depTdbMonthly),
                ExpenseSlidingTab(value: true, label: l10n.depTdbCumul),
              ],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DashboardTwoUp(
            width: width,
            children: [
              for (final block in overview.currencies)
                ExpenseTrendCard(
                  overview: overview,
                  block: block,
                  isYear: isYear,
                  cumulative: cumul,
                  onBucket: onBucket,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  [
                    if (!cumul) l10n.depTdbTapBar,
                    l10n.depTdbNote,
                    if (isYear && overview.salariesVisible)
                      l10n.depTdbNotePayroll,
                  ].join(' '),
                  style: note,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
