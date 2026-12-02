import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_bar_rows.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_cycle_palette.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cycle du bloc « Répartition par cycle et niveau » : son en-tête
/// (chevron, nom, effectif, part du total, filet à sa couleur) qui plie ou
/// déplie la liste de ses niveaux, dans l'ordre scolaire.
///
/// Les barres se comparent **dans le cycle** (le plus gros niveau du cycle
/// est plein) : la légende de chaque ligne dit sa part du cycle.
class EnrollmentCycleGroup extends StatelessWidget {
  final CycleStat cycle;

  /// Les niveaux du cycle ayant reçu au moins une inscription.
  final List<LevelStat> levels;

  /// Effectif de toute la fenêtre, pour la part du cycle.
  final int grandTotal;
  final bool expanded;
  final VoidCallback onToggle;
  final void Function(LevelStat level)? onLevelTap;

  const EnrollmentCycleGroup({
    super.key,
    required this.cycle,
    required this.levels,
    required this.grandTotal,
    required this.expanded,
    required this.onToggle,
    this.onLevelTap,
  });

  static int _percent(int part, int whole) =>
      whole == 0 ? 0 : (part * 100 / whole).round();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = cycleColorForCode(cycle.code);
    final name = cycle.displayLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: expanded,
          child: Tooltip(
            message: expanded
                ? l10n.enrollmentDashboardCycleCollapse(name)
                : l10n.enrollmentDashboardCycleExpand(name),
            child: InkWell(
              onTap: onToggle,
              borderRadius: AppRadius.brSm,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.minTouchTarget,
                ),
                child: Row(
                  children: [
                    AnimatedRotation(
                      turns: expanded ? 0 : -0.25,
                      duration: AppMotion.fast,
                      child: const Icon(
                        Icons.expand_more_rounded,
                        size: AppDimensions.enrollmentCycleChevronSize,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: name,
                          style: AppTypography.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            const TextSpan(text: '  '),
                            TextSpan(
                              text: l10n.enrollmentDashboardCycleShare(
                                l10n.enrollmentDashboardStudentsCount(
                                  cycle.total,
                                ),
                                _percent(cycle.total, grandTotal),
                              ),
                              style: AppTypography.bodySmall.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Container(
          height: AppDimensions.enrollmentCycleRuleHeight,
          color: color,
        ),
        AnimatedSize(
          duration: AppMotion.fast,
          alignment: Alignment.topCenter,
          child: expanded
              ? Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: EteeloBarRows(
                    scale: EteeloBarRowsScale.byMax,
                    alignBars: true,
                    barHeight: AppDimensions.enrollmentCycleBarHeight,
                    labelStyle: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    rows: [
                      for (final level in levels)
                        EteeloBarRow(
                          label: level.displayLabel,
                          caption: l10n.enrollmentDashboardLevelShareOfCycle(
                            _percent(level.value, cycle.total),
                          ),
                          value: level.value,
                          valueLabel: l10n.enrollmentDashboardStudentsCount(
                            level.value,
                          ),
                          color: color,
                          onTap: onLevelTap == null
                              ? null
                              : () => onLevelTap!(level),
                        ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
