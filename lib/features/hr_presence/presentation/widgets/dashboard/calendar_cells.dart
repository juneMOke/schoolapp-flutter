import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_bloom.dart';
import 'package:school_app_flutter/core/components/motion/et_focus_ring.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom d'un agent, figé à gauche ; [compact] : sans avatar ni fonction.
class CalendarAgentCell extends StatelessWidget {
  final HrAttendanceAgent agent;
  final bool compact;

  const CalendarAgentCell({
    super.key,
    required this.agent,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: AppDimensions.minTouchTarget),
    child: Padding(
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.xs,
        bottom: AppSpacing.xs,
        end: AppSpacing.sm,
      ),
      child: Row(
        children: [
          if (!compact) ...[
            PersonAvatar(
              firstName: agent.firstName ?? '',
              lastName: agent.lastName,
              personId: agent.staffMemberId,
              size: AppDimensions.hrPresDashCalendarAvatar,
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  HrPresenceDashLabels.name(agent),
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (agent.jobTitle?.trim() case final job?
                    when job.isNotEmpty && !compact)
                  Text(
                    job,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// La case d'un jour : sa couleur dit le statut, l'info-bulle le nomme.
class CalendarDayCell extends StatelessWidget {
  final HrAttendanceCell cell;
  final String day;

  /// Le rang du jour, donc son tour dans l'éclosion de la ligne.
  final int index;
  final HrAttendanceAgent agent;
  final VoidCallback onTap;

  const CalendarDayCell({
    super.key,
    required this.cell,
    required this.day,
    required this.index,
    required this.agent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sentence = l10n.hrPresDashCalendarCell(
      HrPresenceDashLabels.name(agent),
      HrPresenceDashLabels.fullDay(day, MaterialLocalizations.of(context)),
      HrPresenceDashLabels.cell(cell, l10n),
    );
    return Tooltip(
      message: sentence,
      excludeFromSemantics: true,
      child: Semantics(
        label: sentence,
        button: true,
        excludeSemantics: true,
        onTap: onTap,
        child: EtFocusRing(
          borderRadius: AppRadius.brSm,
          child: InkWell(
            onTap: onTap,
            focusColor: Colors.transparent,
            borderRadius: AppRadius.brSm,
            child: SizedBox(
              height: AppDimensions.minTouchTarget,
              child: Center(
                child: cell == HrAttendanceCell.off
                    ? const SizedBox.shrink()
                    : EtBloom(
                        index: index,
                        child: DashSwatch(
                          color: HrPresenceDashLabels.cellColor(cell),
                          width: AppDimensions.hrPresDashCellWidth,
                          height: AppDimensions.hrPresDashCellHeight,
                          radius: AppSpacing.tight,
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
