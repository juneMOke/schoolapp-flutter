import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/helpers/class_course_labels.dart';
import 'package:school_app_flutter/features/class_courses/presentation/widgets/course_teacher_avatar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le titre d'un domaine : sa couleur, son nom, ses heures.
class CourseDomainBand extends StatelessWidget {
  final CourseDomain domain;
  final Color color;
  final bool carded;

  const CourseDomainBand(
    this.domain,
    this.color, {
    super.key,
    this.carded = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: carded
          ? const EdgeInsets.only(top: AppSpacing.sm)
          : const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
      color: carded ? null : AppColors.crsNoticeFrom,
      child: Wrap(
        spacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            width: AppDimensions.occDomainDot,
            height: AppDimensions.occDomainDot,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadius.brPill,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              domain.label ?? l10n.occOtherDomain,
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          // Aucune heure fixée : « 0 heure » serait faux.
          if (domain.hours > 0)
            Text(
              l10n.occDomainHours(domain.hours),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    );
  }
}

class CourseTeacherCell extends StatelessWidget {
  final ClassCourse course;

  const CourseTeacherCell(this.course, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final teacher = course.teacher;
    return Row(
      spacing: AppSpacing.sm,
      children: [
        if (teacher == null)
          const Icon(
            Icons.person_off_outlined,
            size: AppDimensions.agendaActionIcon,
            color: AppColors.warningInk,
          )
        else
          CourseTeacherAvatar(teacher),
        Expanded(
          child: Text(
            teacher == null
                ? l10n.occToAssign
                : ClassCourseLabels.teacher(l10n, teacher),
            style: AppTypography.bodyMedium.copyWith(
              color: teacher == null
                  ? AppColors.warningInk
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class CourseHoursCell extends StatelessWidget {
  final ClassCourse course;

  const CourseHoursCell(this.course, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return CourseTwoLines(
      ClassCourseLabels.hours(l10n, course),
      ClassCourseLabels.placement(l10n, course),
      ink: course.toPlace ? AppColors.warningInk : null,
    );
  }
}

class CourseTwoLines extends StatelessWidget {
  final String title;
  final String? detail;
  final Color? ink;

  const CourseTwoLines(this.title, this.detail, {super.key, this.ink});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        style: AppTypography.titleSmall.copyWith(
          color: detail == null ? ink : null,
        ),
      ),
      if (detail case final detail?)
        Text(
          detail,
          style: AppTypography.bodySmall.copyWith(
            color: ink ?? AppColors.textMutedAa,
          ),
        ),
    ],
  );
}

class CourseIconAction extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool filled;
  final VoidCallback onPressed;

  const CourseIconAction({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.agendaActionIcon),
    style: IconButton.styleFrom(
      foregroundColor: AppColors.bleuArdoise,
      backgroundColor: filled ? AppColors.bleuArdoiseSoft : null,
      fixedSize: const Size.square(AppDimensions.minTouchTarget),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: BorderSide(
          color: filled ? AppColors.bleuArdoiseSoft : AppColors.border,
        ),
      ),
    ),
  );
}
