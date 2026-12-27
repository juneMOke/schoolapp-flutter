import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/features/hr_presence/domain/register/arrivals_board.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_icon_button.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Arrivés » : la chronologie, par moment puis par heure.
class ArrivalsTimeline extends StatelessWidget {
  final ArrivalsBoard board;
  final ClockTime start;
  final bool frozen;

  /// Faux sur un jour validé ou sans droit : les heures se lisent, les gestes
  /// disparaissent.
  final bool canEdit;

  const ArrivalsTimeline({
    super.key,
    required this.board,
    required this.start,
    required this.frozen,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RegisterPanel(
      icon: Icons.login_rounded,
      title: l10n.hrPresRegArrived,
      count: board.arrivedCount,
      color: AppColors.presenceMarkPresent,
      soft: AppColors.presenceMarkPresentSoft,
      child: board.arrivals.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                l10n.hrPresRegNobodyYet,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final group in board.arrivals) ...[
                    _MomentHeading(switch (group.moment) {
                      ArrivalMoment.beforeStart => l10n.hrPresRegBeforeStart(
                        start.wire,
                      ),
                      ArrivalMoment.tolerated => l10n.hrPresRegTolerated,
                      ArrivalMoment.late => l10n.hrPresRegLateGroup,
                    }),
                    for (final row in group.rows)
                      EtRiseIn(
                        key: ValueKey(row.member.id),
                        child: _ArrivalLine(
                          row: row,
                          frozen: frozen,
                          canEdit: canEdit,
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _MomentHeading extends StatelessWidget {
  final String label;

  const _MomentHeading(this.label);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      left: AppDimensions.hrPresRegHourWidth + AppSpacing.sm,
      top: AppSpacing.xs,
      bottom: AppSpacing.xs,
    ),
    child: Row(
      children: [
        Semantics(
          header: true,
          child: Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        const Expanded(child: Divider(height: 1, color: AppColors.border)),
      ],
    ),
  );
}

/// L'heure, le point sur le fil, et la carte de l'agent.
class _ArrivalLine extends StatelessWidget {
  final StaffDayRow row;
  final bool frozen;
  final bool canEdit;

  const _ArrivalLine({
    required this.row,
    required this.frozen,
    required this.canEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RegisterGestures(context, row, frozen: frozen);
    final tone = PresenceTone.of(row.status);
    final hour = row.record?.arrival?.wire ?? '—';
    final hourText = Text(
      hour,
      textAlign: TextAlign.end,
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w700,
      ),
    );
    return IntrinsicHeight(
      child: Row(
        children: [
          SizedBox(
            width: AppDimensions.hrPresRegHourWidth,
            child: canEdit
                ? Tooltip(
                    message: l10n.hrPresRegFixTime,
                    child: Semantics(
                      button: true,
                      label: '$hour, ${l10n.hrPresRegFixTime}',
                      excludeSemantics: true,
                      onTap: () => unawaited(gestures.editArrival()),
                      child: InkWell(
                        onTap: () => unawaited(gestures.editArrival()),
                        borderRadius: AppRadius.brSm,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: AppDimensions.minTouchTarget,
                          ),
                          child: Center(child: hourText),
                        ),
                      ),
                    ),
                  )
                : Center(child: hourText),
          ),
          const SizedBox(width: AppSpacing.sm),
          _Thread(color: tone.color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs / 2,
              ),
              decoration: BoxDecoration(
                borderRadius: AppRadius.brMd,
                border: Border.all(color: AppColors.border),
              ),
              child: _card(l10n, gestures, tone),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(
    AppLocalizations l10n,
    RegisterGestures gestures,
    PresenceTone tone,
  ) {
    final late = row.status == PresenceStatus.late;
    return Row(
      children: [
        PersonAvatar(
          firstName: row.member.firstName,
          lastName: row.member.lastName,
          personId: row.member.id,
          size: AppDimensions.hrPresRegAvatarSmall,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                row.member.displayName,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.xs),
                        child: Icon(
                          tone.icon,
                          size: AppSpacing.md,
                          color: tone.ink,
                        ),
                      ),
                    ),
                    TextSpan(text: _status(l10n)),
                    if (row.sync != RecordSyncState.synced)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: _SyncDot(label: l10n.hrPresRegOnTablet),
                      ),
                  ],
                ),
                style: AppTypography.bodySmall.copyWith(color: tone.ink),
              ),
            ],
          ),
        ),
        // Justifier reste offert sur un jour validé, jusqu'à la clôture.
        if (late && gestures.canWrite)
          RegisterIconButton(
            icon: Icons.edit_note_rounded,
            label: l10n.hrPresRegJustify,
            onPressed: () => unawaited(gestures.justify()),
          ),
        if (canEdit) ...[
          RegisterIconButton(
            icon: Icons.logout_rounded,
            label: l10n.hrPresRegDeparture,
            onPressed: () => unawaited(gestures.editDeparture()),
          ),
          RegisterIconButton(
            icon: Icons.replay_rounded,
            label: l10n.hrPresRegPutBack,
            onPressed: gestures.clear,
          ),
        ],
      ],
    );
  }

  String _status(AppLocalizations l10n) {
    final record = row.record;
    final justification = record?.justification;
    return [
      if (row.status == PresenceStatus.late) ...[
        l10n.hrPresRegLateBy(record?.lateMinutes ?? 0),
        if (justification == null)
          l10n.hrPresRegToJustify
        else
          l10n.hrPresRegJustifiedBy(
            StaffAttendanceLabels.reason(l10n, justification.reason),
          ),
      ] else
        l10n.hrPresRegOnTime,
      if (record?.departure case final departure?)
        l10n.hrPresRegLeftAt(departure.wire),
    ].join(' · ');
  }
}

class _Thread extends StatelessWidget {
  final Color color;

  const _Thread({required this.color});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: AppDimensions.hrPresRegDot,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const VerticalDivider(color: AppColors.border, thickness: 2),
        Container(
          width: AppDimensions.hrPresRegDot,
          height: AppDimensions.hrPresRegDot,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ],
    ),
  );
}

/// Le point orange : pas encore au serveur.
class _SyncDot extends StatelessWidget {
  final String label;

  const _SyncDot({required this.label});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      label: label,
      child: Container(
        margin: const EdgeInsets.only(left: AppSpacing.tight),
        width: AppDimensions.hrPresRegSyncDot,
        height: AppDimensions.hrPresRegSyncDot,
        decoration: const BoxDecoration(
          color: AppColors.presenceMarkLate,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}
