import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_icon_button.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_sync_mark.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte d'un agent arrivé : son nom, son statut, l'état de l'envoi, et ses
/// gestes.
class ArrivalCard extends StatelessWidget {
  final StaffDayRow row;
  final RegisterGestures gestures;
  final bool canEdit;

  /// Au téléphone, les gestes passent sous le nom.
  final bool compact;

  const ArrivalCard({
    super.key,
    required this.row,
    required this.gestures,
    required this.canEdit,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final actions = _actions(l10n);
    final below = compact && actions.isNotEmpty;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Row(
              children: [
                PersonAvatar(
                  firstName: row.member.firstName,
                  lastName: row.member.lastName,
                  personId: row.member.id,
                  size: AppDimensions.hrPresRegAvatarSmall,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: _identity(l10n)),
                if (!below) ...actions,
              ],
            ),
          ),
          if (below)
            Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          if (canEdit) RegisterRetryLine(row: row, onRetry: gestures.retry),
        ],
      ),
    );
  }

  Widget _identity(AppLocalizations l10n) {
    final tone = PresenceTone.of(row.status);
    return Column(
      mainAxisSize: MainAxisSize.min,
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
                  child: Icon(tone.icon, size: AppSpacing.md, color: tone.ink),
                ),
              ),
              TextSpan(text: _status(l10n)),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: RegisterSyncDot(row: row),
              ),
            ],
          ),
          style: AppTypography.bodySmall.copyWith(color: tone.ink),
        ),
      ],
    );
  }

  List<Widget> _actions(AppLocalizations l10n) => [
    // Justifier reste offert sur un jour validé, jusqu'à la clôture.
    if (row.status == PresenceStatus.late && gestures.canWrite)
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
  ];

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
