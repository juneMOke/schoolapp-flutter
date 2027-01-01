import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_chart_scale.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_cumulative_painter.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_bucket_range.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_chart_frame.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le fonctionnement cumulé depuis la rentrée, contre l'année précédente en
/// pointillé. La paie n'y est pas : elle manque à l'historique.
class ExpenseCumulativeChart extends StatelessWidget {
  final ExpenseOverviewCurrency block;
  final String schoolYear;
  final Color ink;
  final DateTime today;

  const ExpenseCumulativeChart({
    super.key,
    required this.block,
    required this.schoolYear,
    required this.ink,
    required this.today,
  });

  static List<int> _sums(Iterable<int> values) {
    var sum = 0;
    return [for (final v in values) sum += v];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final series = block.series;
    final current = _sums([
      for (final b in series)
        if (!ExpenseBucketRange.start(b).isAfter(today)) b.operating,
    ]);
    final previous = block.hasPreviousYear
        ? _sums([for (final b in series) b.previousYear ?? 0])
        : const <int>[];
    final scale = ExpenseChartScale.of([...current, ...previous]);
    final total = current.lastOrNull ?? 0;
    final percent = block.trend.percent;
    final end = [
      ExpenseOverviewLabels.shortMoney(context, total, block.currency),
      if (percent != null) ExpenseOverviewLabels.signed(l10n, percent),
    ].join(' · ');
    return Semantics(
      label:
          '${l10n.depTdbRunning}, '
          '${ExpenseRegisterLabels.amount(total, block.currency)}'
          '${previous.isEmpty ? '' : ', ${l10n.depTdbTipPrevious(ExpenseOverviewLabels.previousLabel(l10n, schoolYear), ExpenseRegisterLabels.amount(previous.last, block.currency))}'}',
      excludeSemantics: true,
      child: ExpenseChartFrame(
        scale: scale,
        child: LayoutBuilder(
          builder: (context, box) {
            final column = series.isEmpty
                ? box.maxWidth
                : box.maxWidth / series.length;
            return Column(
              children: [
                Expanded(
                  child: ChartEntrance(
                    builder: (context, motion) => CustomPaint(
                      size: Size.infinite,
                      painter: ExpenseCumulativePainter(
                        current: current,
                        previous: previous,
                        columns: series.length,
                        scale: scale,
                        ink: ink,
                        progress: motion.progress,
                        endLabel: end,
                        textScaler: MediaQuery.textScalerOf(context),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: AppDimensions.depTdbLabelRow,
                  child: Row(
                    children: [
                      for (final b in series)
                        Expanded(
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                ExpenseOverviewLabels.bucket(
                                  context,
                                  b,
                                  tight:
                                      column <
                                      AppDimensions.depTdbValueLabelMin,
                                ),
                                style: AppTypography.labelSmall.copyWith(
                                  color: AppColors.textMutedAa,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
