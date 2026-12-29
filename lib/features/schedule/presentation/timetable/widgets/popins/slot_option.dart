import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/conflict_messages.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/teacher_short_name.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cours proposé pour un créneau.
class SlotOption extends StatelessWidget {
  final TimetableCourse course;
  final Color tone;
  final bool current;

  /// La classe qui occupe l'enseignant à ce créneau ; `null` : libre.
  final TeacherBooking? blocking;
  final int placed;
  final VoidCallback onChosen;

  const SlotOption({
    super.key,
    required this.course,
    required this.tone,
    required this.current,
    required this.blocking,
    required this.placed,
    required this.onChosen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocking = this.blocking;
    final blocked = blocking != null;
    final planned = course.weeklyHours;
    final teacher = course.teacherLabel?.trim() ?? '';
    final detail = blocking == null
        ? teacher
        : l10n.teacherBusy(teacherShortName(teacher), blocking);
    final badge = blocked
        ? TimetableBadge.blocked(l10n.classTimetableConflict)
        : planned == null
        ? null
        : planned > placed
        ? TimetableBadge.pending(l10n.classTimetableRemaining(planned - placed))
        : planned == placed
        ? TimetableBadge.good(l10n.classTimetableHoursOf(placed, planned))
        : TimetableBadge.blocked(l10n.classTimetableOver(placed - planned));
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          CourseIconTile(tone: tone, blocked: blocked),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  course.branchLabel,
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    style: AppTypography.labelSmall.copyWith(
                      color: blocked
                          ? AppColors.error
                          : AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          ?badge,
          if (current)
            const Icon(
              Icons.check_rounded,
              size: AppDimensions.agdTtStepIcon,
              color: AppColors.terreCuiteInk,
            ),
        ],
      ),
    );
    return Semantics(
      button: true,
      enabled: !blocked,
      selected: current,
      child: MergeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: blocked ? null : onChosen,
            borderRadius: AppRadius.brLg,
            child: EdgedPanel(
              tone: blocked
                  ? AppColors.error
                  : current
                  ? AppColors.terreCuite
                  : tone,
              radius: AppRadius.brLg,
              tinted: blocked,
              strong: current,
              child: blocked
                  ? ClipRRect(
                      borderRadius: AppRadius.brLg,
                      child: CustomPaint(
                        painter: const HatchPainter(
                          color: AppColors.agdTtConflictStripe,
                          gap: AppDimensions.agdTtSuspendedHatchGap,
                          stroke: AppDimensions.agdTtSuspendedHatchStroke,
                        ),
                        child: row,
                      ),
                    )
                  : row,
            ),
          ),
        ),
      ),
    );
  }
}
