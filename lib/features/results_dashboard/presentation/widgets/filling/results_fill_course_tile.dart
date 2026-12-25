import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_course_bits.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class ResultsFillCourseTile extends StatelessWidget {
  final ResultsCourseFill course;
  final bool open;
  final VoidCallback onToggle;

  const ResultsFillCourseTile({
    super.key,
    required this.course,
    required this.open,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = course.empty ? AppColors.rdLate : AppColors.rdAlmost;
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.rdNeutralCell),
      ),
      // La bande colorée se peint dans le contenu rogné : un bord de deux
      // couleurs ne se combine pas avec un rayon.
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: color, width: AppDimensions.rdCourseEdge),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ResultsFillToggle(
                open: open,
                onTap: onToggle,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.label,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.bleuProfond,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            course.teacher ?? l10n.rdNoTeacher,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textMutedAa,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: compact
                          ? AppDimensions.rdCourseGaugeCompact
                          : AppDimensions.rdCourseGauge,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            course.empty
                                ? l10n.rdNoMarkTitle
                                : '${course.filled} / ${course.expected}',
                            textAlign: TextAlign.end,
                            style: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: course.empty
                                  ? AppColors.rdLateInk
                                  : AppColors.rdAlmostInk,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          ResultsGauge(
                            percent: course.expected == 0
                                ? null
                                : 100 * course.filled / course.expected,
                            color: color,
                            track: AppColors.rdNeutralSoft,
                            height: AppDimensions.rdCourseGaugeHeight,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              EteeloDisclosure(
                open: open,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.rdTilePad,
                    0,
                    AppDimensions.rdTilePad,
                    AppSpacing.md,
                  ),
                  child: Wrap(
                    spacing: AppSpacing.tight,
                    runSpacing: AppSpacing.tight,
                    children: [
                      for (final s in course.studentsWithout)
                        ResultsFillChip(
                          text: s.fullName,
                          fill: AppColors.rtbLateSurface,
                          line: AppColors.rdAlmostLine,
                          ink: AppColors.textPrimary,
                          avatar: PersonAvatar(
                            firstName: s.prenom ?? s.postnom ?? '',
                            lastName: s.nom,
                            personId: s.studentId,
                            size: AppDimensions.rdChipAvatar,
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
    );
  }
}
