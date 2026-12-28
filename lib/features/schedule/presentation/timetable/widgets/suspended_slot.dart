import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/color_mix.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_grid_marks.dart';

/// Un créneau d'un jour sans cours, hachuré à la teinte de l'événement : le
/// premier du jour nomme l'événement, les autres barrent leur cours.
class SuspendedSlot extends StatelessWidget {
  final ScheduleClosedDay closed;
  final bool first;
  final String? course;

  const SuspendedSlot({
    super.key,
    required this.closed,
    this.first = false,
    this.course,
  });

  @override
  Widget build(BuildContext context) {
    final tone = closed.tone ?? AppColors.textSecondary;
    final course = this.course;
    final Widget? content = first
        ? Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              if (closed.icon case final icon?)
                Icon(icon, size: AppSpacing.md, color: tone),
              Flexible(
                child: Text(
                  closed.period,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTypography.labelSmall.copyWith(
                    color: tone,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        : course == null
        ? null
        : Text(
            course,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTypography.labelSmall.copyWith(
              color: tone.withValues(alpha: AppDimensions.agdTtSuspendedText),
              decoration: TextDecoration.lineThrough,
            ),
          );
    return Tooltip(
      message: [closed.header, closed.period, ?course].join(' · '),
      child: ClipRRect(
        borderRadius: AppRadius.brMd,
        child: CustomPaint(
          painter: HatchPainter(
            color: tone.withValues(alpha: AppDimensions.agdTtSuspendedVeil),
            gap: AppDimensions.agdTtSuspendedHatchGap,
            stroke: AppDimensions.agdTtSuspendedHatchStroke,
          ),
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSpacing.xs),
            decoration: BoxDecoration(
              borderRadius: AppRadius.brMd,
              border: Border.all(
                color: ColorMix.mix(AppColors.surfaceRaised, tone, 0.35),
              ),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}
