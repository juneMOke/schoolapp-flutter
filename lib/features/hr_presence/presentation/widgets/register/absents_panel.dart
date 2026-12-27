import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arrivals_motion.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/arriving_row.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_icon_button.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_sync_mark.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Absents » : justifiée, ou retenue sur la paie.
class AbsentsPanel extends StatelessWidget {
  final List<StaffDayRow> rows;
  final bool frozen;
  final bool canEdit;
  final ArrivalsMotion motion;

  const AbsentsPanel({
    super.key,
    required this.rows,
    required this.frozen,
    required this.canEdit,
    required this.motion,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return RegisterPanel(
      icon: Icons.highlight_off,
      title: l10n.hrPresRegAbsents,
      count: rows.length,
      color: AppColors.presenceMarkAbsent,
      soft: AppColors.presenceMarkAbsentSoft,
      child: rows.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Text(
                l10n.hrPresRegNoAbsent,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            )
          : Column(
              children: [
                for (final (index, row) in rows.indexed) ...[
                  if (index > 0)
                    const Divider(height: 1, color: AppColors.border),
                  ArrivingRow(
                    key: ValueKey(row.member.id),
                    id: row.member.id,
                    status: row.status,
                    landed: motion.hasLanded(row.member.id),
                    child: _line(context, l10n, row),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _line(BuildContext context, AppLocalizations l10n, StaffDayRow row) {
    final gestures = RegisterGestures(context, row, frozen: frozen);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.tight,
      ),
      child: Column(
        children: [
          _person(l10n, gestures, row),
          if (canEdit) RegisterRetryLine(row: row, onRetry: gestures.retry),
        ],
      ),
    );
  }

  Widget _person(
    AppLocalizations l10n,
    RegisterGestures gestures,
    StaffDayRow row,
  ) {
    final justification = row.record?.justification;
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
                  // Un vacataire à l'heure n'a pas de retenue : il n'est
                  // payé que de ses heures.
                  text: justification == null
                      ? row.isHourly
                            ? l10n.hrPresRegRowUnjustified
                            : l10n.hrPresRegAbsentUnjustified
                      : l10n.hrPresRegAbsentJustified(
                          StaffAttendanceLabels.reason(
                            l10n,
                            justification.reason,
                          ),
                        ),
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: RegisterSyncDot(row: row),
                    ),
                  ],
                ),
                style: AppTypography.bodySmall.copyWith(
                  color: justification == null
                      ? AppColors.presenceMarkAbsentInk
                      : AppColors.presenceMarkPresentInk,
                ),
              ),
            ],
          ),
        ),
        if (gestures.canWrite)
          OutlinedButton(
            onPressed: () => unawaited(gestures.justify()),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              foregroundColor: AppColors.financeInk,
              textStyle: AppTypography.labelMedium,
              side: const BorderSide(color: AppColors.border),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
            ),
            child: Text(l10n.hrPresRegJustify),
          ),
        if (canEdit)
          RegisterIconButton(
            icon: Icons.replay_rounded,
            label: l10n.hrPresRegPutBack,
            onPressed: gestures.clear,
          ),
      ],
    );
  }
}
