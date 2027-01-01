import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/course/cote_course_mark.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cours de l'étape : son anneau, son nom, « 10 / 11 · sur 20 » — ou
/// « Complet », « 1 hors barème », « 1 à vérifier » (R4). [boxed] : dans la
/// rangée du téléphone, chaque cours a son cadre.
class CoteCourseListItem extends StatelessWidget {
  final CoteCourseItem item;
  final int students;
  final bool selected;
  final bool boxed;
  final VoidCallback onTap;

  const CoteCourseListItem({
    super.key,
    required this.item,
    required this.students,
    required this.selected,
    required this.onTap,
    this.boxed = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motion = resultsMotion(context);
    final complete = item.completeFor(students);
    final radius = BorderRadius.circular(AppDimensions.coteListItemRadius);
    final (String lead, Color? alert) = item.cours.arrete
        ? (l10n.coteCourseStopped, null)
        : item.invalid > 0
        ? (l10n.coteCourseInvalidCount(item.invalid), AppColors.error)
        : item.alerts > 0
        ? (l10n.coteCourseCheckCount(item.alerts), AppColors.warningInk)
        : complete
        ? (l10n.coteCourseCompleteShort, null)
        : (l10n.coteCourseListDone(item.done, students), null);
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.cours.branche,
          maxLines: boxed ? 1 : 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.bleuProfond,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: lead,
                style: alert == null
                    ? null
                    : TextStyle(color: alert, fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ' · ${l10n.coteCourseOutOf(item.max)}'),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textMutedAa,
            fontWeight: FontWeight.w400,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    return Semantics(
      button: true,
      selected: selected,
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
          child: Material(
            color: selected
                ? AppColors.bleuArdoiseSoft
                : boxed
                ? AppColors.surfaceRaised
                : hovered
                ? AppColors.surface
                : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: selected
                  ? const BorderSide(color: AppColors.coteListActiveBorder)
                  : boxed
                  ? const BorderSide(color: AppColors.border)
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
                          ? AppColors.bleuArdoise
                          : Colors.transparent,
                      width: AppDimensions.coteListActiveRule,
                    ),
                  ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.tight,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: boxed ? MainAxisSize.min : MainAxisSize.max,
                  children: [
                    CoteCourseMark(
                      fraction: students == 0 ? 0 : item.done / students,
                      complete: complete,
                      invalid: item.invalid > 0,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (boxed)
                      ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppDimensions.coteStripTextMax,
                        ),
                        child: texts,
                      )
                    else
                      Expanded(child: texts),
                    if (boxed) const SizedBox(width: AppSpacing.tight),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
