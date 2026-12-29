import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/teacher_short_name.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';

/// Une séance dans la grille d'une classe : le cours à la teinte de son
/// domaine et le nom court de l'enseignant. En conflit, hors programme ou
/// refusée, elle passe au rouge rayé, sa raison en info-bulle.
class ClassSessionChip extends StatelessWidget {
  final TimetableCell cell;
  final Color tone;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final SessionEmphasis emphasis;
  final String? alert;

  /// La séance en cours, et comment la dire.
  final String? now;

  /// Survol, focus ou appui : la séance repère son cours.
  final ValueChanged<bool>? onHover;

  const ClassSessionChip({
    super.key,
    required this.cell,
    required this.tone,
    required this.semanticsLabel,
    this.onTap,
    this.emphasis = SessionEmphasis.normal,
    this.alert,
    this.now,
    this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    final alert = this.alert;
    final now = this.now;
    final tone = alert == null ? this.tone : AppColors.error;
    final teacher = teacherShortName(cell.teacherLabel);
    final body = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (alert != null) ...[
                Icon(
                  Icons.warning_amber_rounded,
                  size: AppSpacing.md,
                  color: tone,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Expanded(
                child: Text(
                  cell.subjectLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelMedium.copyWith(
                    color: tone,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (now != null)
                Container(
                  width: AppDimensions.timetableNowDot,
                  height: AppDimensions.timetableNowDot,
                  decoration: const BoxDecoration(
                    color: AppColors.terreCuite,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          if (teacher.isNotEmpty)
            Row(
              children: [
                const Icon(
                  Icons.person_outline,
                  size: AppSpacing.md,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs / 2),
                Expanded(
                  child: Text(
                    teacher,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
    final panel = EdgedPanel(
      tone: tone,
      strong: emphasis == SessionEmphasis.linked,
      child: alert == null
          ? body
          : ClipRRect(
              borderRadius: AppRadius.brMd,
              child: CustomPaint(
                painter: const HatchPainter(
                  color: AppColors.agdTtConflictStripe,
                  gap: AppDimensions.agdTtSuspendedHatchGap,
                  stroke: AppDimensions.agdTtSuspendedHatchStroke,
                ),
                child: body,
              ),
            ),
    );
    return Tooltip(
      message: [
        cell.subjectLabel,
        if (cell.teacherLabel.trim().isNotEmpty) cell.teacherLabel,
        ?alert,
      ].join(' · '),
      excludeFromSemantics: true,
      child: AnimatedOpacity(
        duration: etDuration(context, AppMotion.fast),
        opacity: emphasis == SessionEmphasis.dimmed
            ? AppDimensions.timetableDimmedOpacity
            : 1,
        child: Semantics(
          button: onTap != null,
          onTap: onTap,
          excludeSemantics: true,
          label: [semanticsLabel, ?now, ?alert].join(' · '),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              onHover: onHover,
              onFocusChange: onHover,
              // Au doigt, l'appui repère comme le survol.
              onHighlightChanged: onHover,
              borderRadius: AppRadius.brMd,
              child: panel,
            ),
          ),
        ),
      ),
    );
  }
}
