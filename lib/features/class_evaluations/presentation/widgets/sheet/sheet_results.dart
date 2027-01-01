import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_facts.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/helpers/class_evaluation_labels.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/trend_chart.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Résultats » : la moyenne, la répartition, la place dans l'année.
class SheetResults extends StatelessWidget {
  final EvaluationSheet data;
  final CourseEvaluations? course;
  final DateTime today;
  final ValueChanged<String> onOpen;

  const SheetResults({
    super.key,
    required this.data,
    required this.course,
    required this.today,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final results = data.results;
    if (results == null) {
      return EteeloEmptyResult(
        label: l10n.oevNoMarks,
        description: ClassEvaluationLabels.daysFrom(today, data.line.date) >= 0
            ? l10n.oevTakesPlace(SuiviLabels.date(context, data.line.date))
            : l10n.oevNotEntered,
        medallionIcon: Icons.show_chart_rounded,
        fullWidthCard: true,
      );
    }
    final curve = course?.curve ?? const <EvaluationLine>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ResultsPanel(
          icon: Icons.bar_chart_rounded,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.bleuArdoiseSoft,
          title: l10n.oevDistribution,
          subtitle: l10n.oevDistributionHint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.lg,
            children: [
              FactGrid(
                facts: [
                  (
                    l10n.crsEvColAverage,
                    ClassEvaluationLabels.percent(results.average),
                  ),
                  (
                    l10n.oevRange,
                    l10n.crsEvRange(
                      ClassEvaluationLabels.percent(results.min),
                      ClassEvaluationLabels.percent(results.max),
                    ),
                  ),
                  (l10n.crsEvBandLow, l10n.oevStudents(results.below50)),
                  (l10n.crsEvBandMiddle, l10n.oevStudents(results.from50to69)),
                  (l10n.crsEvBandHigh, l10n.oevStudents(results.from70)),
                ],
              ),
              _Buckets(results.buckets),
            ],
          ),
        ),
        if (curve.length > 1)
          ResultsPanel(
            icon: Icons.show_chart_rounded,
            tone: AppColors.bleuArdoise,
            toneSoft: AppColors.bleuArdoiseSoft,
            title: l10n.oevInYear,
            subtitle: l10n.oevInYearHint,
            child: TrendChart(
              labels: [for (final e in curve) '${e.date.day}/${e.date.month}'],
              classroom: [for (final e in curve) e.average],
              selected: curve.indexWhere((e) => e.id == data.line.id),
              onSelected: (i) => onOpen(curve[i].id),
              semantics: l10n.oevTrendSpoken(
                curve.length,
                ClassEvaluationLabels.percent(curve.last.average),
              ),
            ),
          ),
      ],
    );
  }
}

/// Dix barres, de 0 à 100 %, dans les couleurs des résultats.
class _Buckets extends StatelessWidget {
  final List<int> buckets;

  const _Buckets(this.buckets);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final most = buckets.fold(1, (a, b) => a > b ? a : b);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: AppSpacing.xs,
      children: [
        for (final (i, count) in buckets.indexed)
          Expanded(
            child: Semantics(
              label: l10n.oevBucketSpoken(
                l10n.oevStudents(count),
                i * 10,
                (i + 1) * 10,
              ),
              excludeSemantics: true,
              child: Column(
                spacing: AppSpacing.xs,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      count == 0 ? '' : '$count',
                      style: AppTypography.labelMedium,
                    ),
                  ),
                  Container(
                    height:
                        AppSpacing.xs +
                        AppDimensions.oevBucketHeight * count / most,
                    decoration: BoxDecoration(
                      color: count == 0
                          ? AppColors.border
                          : SuiviLabels.band(MarkBand.of(i * 10)).bar,
                      borderRadius: AppRadius.brSm,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${i * 10}',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
