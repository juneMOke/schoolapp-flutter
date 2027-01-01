import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La moyenne, les élèves classés, puis réussissent / proches / en
/// difficulté : chaque ligne ouvre sa liste (R12).
class ResultsRateSplit extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsRateSplit({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final figures = dashboard.chiffresCles;
    final header = dashboard.entete;
    final compared = figures.comparaison;
    final delta = compared?.moyenneDeltaPts;
    final points = delta == null ? null : ResultsFormat.deltaPoints(delta);
    final total = figures.elevesClasses;
    final rows = [
      if (figures.reussites case final n?)
        (
          n,
          l10n.rdRowPassing,
          AppColors.rdReady,
          ResultsStudentFilter.passing,
          l10n.rdListPassing(header.seuil, header.scopeLibelle),
        ),
      if (figures.proches case final n?)
        (
          n,
          l10n.rdRowNear,
          AppColors.rdAlmost,
          ResultsStudentFilter.near,
          l10n.rdListNear(header.scopeLibelle),
        ),
      if (figures.enDifficulte case final n?)
        (
          n,
          l10n.rdRowStruggling,
          AppColors.rdLate,
          ResultsStudentFilter.struggling,
          l10n.rdListStruggling(header.scopeLibelle),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _tile(
                  l10n.rdAverage,
                  figures.moyenne,
                  '%',
                  AppColors.bleuArdoise,
                  delta == null
                      ? null
                      : Text(
                          l10n.rdDeltaSince(
                            l10n.rtbDeltaPts(
                              points! > 0 ? '+$points' : '$points',
                            ),
                            compared!.code,
                          ),
                          style: AppTypography.labelMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: points < 0
                                ? AppColors.rdLateInk
                                : AppColors.rdReadyInk,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppDimensions.rdFriseGap),
              Expanded(
                child: _tile(
                  l10n.rdRanked,
                  total.toDouble(),
                  '/ ${figures.effectif}',
                  AppColors.bleuProfond,
                  null,
                ),
              ),
            ],
          ),
        ),
        if (rows.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          ExcludeSemantics(
            child: _Bar(parts: [for (final r in rows) (r.$1, r.$3)]),
          ),
          const SizedBox(height: AppSpacing.tight),
          for (final (count, label, color, filter, title) in rows)
            _Row(
              count: count,
              label: label,
              color: color,
              share: total == 0 ? 0 : (100 * count / total).round(),
              onTap: count == 0
                  ? null
                  : () => openResultsStudents(
                      context,
                      dashboard,
                      filter: filter,
                      title: title,
                    ),
            ),
        ],
      ],
    );
  }

  Widget _tile(
    String label,
    double? value,
    String unit,
    Color ink,
    Widget? foot,
  ) => Container(
    constraints: const BoxConstraints(minHeight: AppDimensions.rdTileStat),
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.rdTilePad,
      vertical: AppDimensions.rdFriseGap,
    ),
    decoration: BoxDecoration(
      color: AppColors.rdFigure,
      borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              ResultsCount(
                value: value,
                format: (v) => '${v.round()}',
                style: AppTypography.rdStatFigure.copyWith(color: ink),
              ),
              const SizedBox(width: AppSpacing.tight),
              Text(
                unit,
                style: AppTypography.finance.copyWith(
                  color: AppColors.textMutedAa,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        ?foot,
      ],
    ),
  );
}

class _Bar extends StatelessWidget {
  final List<(int, Color)> parts;

  const _Bar({required this.parts});

  @override
  Widget build(BuildContext context) {
    final shown = parts.where((p) => p.$1 > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimensions.rdSummaryBar / 2),
      child: SizedBox(
        height: AppDimensions.rdSummaryBar,
        child: shown.isEmpty
            ? const ColoredBox(color: AppColors.rdNeutralSoft)
            : Row(
                children: [
                  for (final (i, (count, color)) in shown.indexed) ...[
                    if (i > 0) const SizedBox(width: AppDimensions.rdSplitGap),
                    Expanded(
                      flex: count,
                      child: ColoredBox(
                        color: color,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final int count;
  final String label;
  final Color color;
  final int share;
  final VoidCallback? onTap;

  const _Row({
    required this.count,
    required this.label,
    required this.color,
    required this.share,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = AppTypography.resultsBannerText.copyWith(
      color: AppColors.textMutedAa,
    );
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimensions.rdFriseCellRadius),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: pointerTarget(context, AppDimensions.rdSplitHeight),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.tight),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(
                      AppDimensions.rdSplitGap,
                    ),
                  ),
                  child: const SizedBox.square(
                    dimension: AppDimensions.rdSplitDot,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: AppDimensions.rdSplitCount,
                  ),
                  child: Text(
                    '$count',
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.bleuProfond,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    label,
                    style: AppTypography.resultsBannerText.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text('$share %', style: muted),
                const SizedBox(width: AppSpacing.tight),
                Icon(
                  Icons.chevron_right_rounded,
                  size: AppDimensions.rdTabIcon,
                  color: onTap == null
                      ? Colors.transparent
                      : AppColors.textMutedAa,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
