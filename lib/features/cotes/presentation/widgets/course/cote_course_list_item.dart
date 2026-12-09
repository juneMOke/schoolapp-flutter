import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de la liste des cours : nom, « sur 20 », « 10/11 » et la jauge
/// (ambre, verte une fois complet) ; complet, une coche verte remplace le
/// compte avec un rebond. Au survol, la ligne glisse un peu vers la droite —
/// sauf la ligne active, qui porte le fond bleu pâle et le filet.
class CoteCourseListItem extends StatelessWidget {
  final CoteCourseItem item;
  final int students;
  final bool selected;
  final VoidCallback onTap;

  const CoteCourseListItem({
    super.key,
    required this.item,
    required this.students,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final complete = item.completeFor(students);
    final motion = resultsMotion(context);
    final radius = BorderRadius.circular(AppDimensions.coteListItemRadius);
    final count = complete
        ? const ResultsPop(
            key: ValueKey('done'),
            child: Icon(
              Icons.check_circle_rounded,
              size: AppDimensions.coteListCheck,
              color: AppColors.vertSavane,
            ),
          )
        : Text(
            l10n.coteCourseCount(item.done, students),
            key: const ValueKey('count'),
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
    return Semantics(
      button: true,
      selected: selected,
      label: complete
          ? l10n.coteCourseCompleteSemantics(item.cours.branche)
          : null,
      child: ResultsHover(
        builder: (context, hovered) => TweenAnimationBuilder<double>(
          tween: Tween(
            end: hovered && !selected && motion
                ? AppDimensions.coteListHoverShift
                : 0,
          ),
          duration: AppMotion.medium,
          curve: AppMotion.outCurve,
          builder: (context, dx, child) =>
              Transform.translate(offset: Offset(dx, 0), child: child),
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Material(
              color: selected
                  ? AppColors.bleuArdoiseSoft
                  : hovered
                  ? AppColors.surface
                  : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: radius,
                side: selected
                    ? const BorderSide(color: AppColors.coteListActiveBorder)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: AppDimensions.minTouchTarget,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: selected
                            ? AppColors.bleuProfond
                            : Colors.transparent,
                        width: AppDimensions.coteListActiveRule,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.sm,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.cours.branche,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.labelLarge.copyWith(
                                    color: AppColors.textPrimary,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  item.invalid > 0
                                      ? l10n.coteCourseInvalidCount(
                                          item.invalid,
                                        )
                                      : l10n.coteCourseOutOf(item.max),
                                  style: AppTypography.labelSmall.copyWith(
                                    color: item.invalid > 0
                                        ? AppColors.error
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          AnimatedSwitcher(
                            duration: motion ? AppMotion.fast : Duration.zero,
                            child: count,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      ResultsGauge(
                        percent: students == 0 ? 0 : item.done * 100 / students,
                        color: complete
                            ? AppColors.vertSavane
                            : AppColors.warning,
                        height: AppDimensions.coteListGauge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
