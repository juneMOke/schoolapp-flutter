import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_file_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Retards et absences » : chaque incident, et le geste qui le justifie —
/// possible sur un jour validé, plus une fois le mois clos.
class AgentWindowIncidents extends StatelessWidget {
  final List<HrAttendanceDay> incidents;
  final bool closed;
  final ValueChanged<String> onJustify;

  const AgentWindowIncidents({
    super.key,
    required this.incidents,
    required this.closed,
    required this.onJustify,
  });

  @override
  Widget build(BuildContext context) => PermissionAware(
    builder: (context) {
      final l10n = AppLocalizations.of(context)!;
      final toJustify = incidents.where((day) => !day.isJustified).length;
      final note = AppTypography.bodySmall.copyWith(
        color: AppColors.textMutedAa,
      );
      final canJustify =
          !closed &&
          PermissionGate.allowsAccess(context, kStaffAttendanceWriteAccess);
      return AgentWindowCard(
        icon: Icons.warning_amber_rounded,
        title: l10n.hrPresFileIncidents,
        trailing: toJustify == 0
            ? null
            : AgentWindowPill(
                label: l10n.hrPresFileToJustify(toJustify),
                fill: AppColors.presenceMarkLateSoft,
                ink: AppColors.presenceMarkLateInk,
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            if (incidents.isEmpty)
              Text(l10n.hrPresFileIncidentsNone, style: note),
            for (final day in incidents)
              _Incident(
                day: day,
                onJustify: canJustify ? () => onJustify(day.date) : null,
              ),
            if (closed && incidents.isNotEmpty)
              Text(l10n.hrPresFileMonthClosed, style: note),
          ],
        ),
      );
    },
  );
}

class _Incident extends StatelessWidget {
  final HrAttendanceDay day;
  final VoidCallback? onJustify;

  const _Incident({required this.day, required this.onJustify});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tone = PresenceTone.of(day.status);
    final reason = day.reason;
    final arrival = day.arrival;
    final detail = [
      if (day.status == PresenceStatus.late) ...[
        l10n.hrPresFileLateLine(day.lateMinutes),
        if (arrival != null) l10n.hrPresFileArrivedAt(arrival),
      ] else
        reason == null
            ? l10n.hrPresFileLegendUnjustified
            : l10n.hrPresFileLegendJustified,
      if (reason != null) StaffAttendanceLabels.reason(l10n, reason),
    ].join(' · ');
    final texts = Row(
      children: [
        Container(
          width: AppDimensions.hrPresFileIncidentIcon,
          height: AppDimensions.hrPresFileIncidentIcon,
          decoration: BoxDecoration(
            color: tone.border.withValues(alpha: 0.5),
            borderRadius: AppRadius.brSm,
          ),
          child: Icon(tone.icon, size: AppSpacing.lg, color: tone.ink),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                HrPresenceFileLabels.capitalized(
                  PresenceLabels.longDay(
                    MaterialLocalizations.of(context),
                    day.date,
                  ),
                ),
                style: AppTypography.labelMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                detail,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final action = _action(l10n);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + AppSpacing.xs / 2,
        vertical: AppSpacing.tight,
      ),
      decoration: BoxDecoration(
        color: tone.soft.withValues(alpha: 0.6),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.border),
      ),
      child: LayoutBuilder(
        builder: (context, box) =>
            box.maxWidth < AppDimensions.hrPresFileTile * 1.5
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  texts,
                  Align(alignment: Alignment.centerRight, child: action),
                ],
              )
            : Row(
                children: [
                  Expanded(child: texts),
                  const SizedBox(width: AppSpacing.sm),
                  action,
                ],
              ),
      ),
    );
  }

  /// « Justifier », ou « Justifié » que l'on peut reprendre.
  Widget _action(AppLocalizations l10n) {
    if (onJustify == null) {
      return day.isJustified
          ? AgentWindowPill(
              label: l10n.hrPresFileJustified,
              fill: AppColors.presenceMarkPresentSoft,
              ink: AppColors.presenceMarkPresentInk,
            )
          : const SizedBox.shrink();
    }
    return KubaButton(
      label: day.isJustified ? l10n.hrPresFileJustified : l10n.hrPresRegJustify,
      icon: day.isJustified ? Icons.check_rounded : null,
      tone: day.isJustified ? KubaButtonTone.outline : KubaButtonTone.caution,
      dense: true,
      height: AppDimensions.hrPresFileSquare,
      onPressed: onJustify,
    );
  }
}
