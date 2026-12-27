import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/layout/tap_target_height.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_row_controls.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/status_segment.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_presence_view.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_hourly_badge.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_row_controls.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un agent de la liste détaillée : son nom et ses heures, son statut, son
/// retard et sa justification — en colonnes, ou empilés au téléphone.
class RegisterListRow extends StatelessWidget {
  final StaffDayRow row;
  final bool frozen;
  final bool stacked;

  const RegisterListRow({
    super.key,
    required this.row,
    required this.frozen,
    required this.stacked,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gestures = RegisterGestures(context, row, frozen: frozen);
    final tone = PresenceTone.of(row.status);
    final marked = row.status != PresenceStatus.none;
    final segment = StatusSegment(
      agent: row.member.displayName,
      selected: row.status,
      onChoose: gestures.choose,
    );
    final identity = _identity(l10n, gestures);
    final detail = _detail(context, l10n, gestures);
    return Container(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            width: AppSpacing.xs,
            color: marked ? tone.color : Colors.transparent,
          ),
        ),
        gradient: !marked
            ? null
            : LinearGradient(
                colors: [tone.soft, tone.soft.withValues(alpha: 0)],
                stops: const [0, 0.25],
              ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                identity,
                segment,
                if (row.status.isIncident || row.sync == RecordSyncState.failed)
                  detail,
              ],
            )
          : Row(
              children: [
                Expanded(flex: 5, child: identity),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  width: AppDimensions.hrPresRegStatusColumn,
                  child: segment,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(flex: 4, child: detail),
              ],
            ),
    );
  }

  Widget _identity(AppLocalizations l10n, RegisterGestures gestures) {
    final member = row.member;
    final name = AppTypography.labelLarge.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
    );
    final record = row.record;
    final came = row.status.hasArrival;
    return Row(
      crossAxisAlignment: came
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        if (row.status == PresenceStatus.none)
          PersonAvatar(
            firstName: member.firstName,
            lastName: member.lastName,
            personId: member.id,
            size: AppDimensions.hrPresRegAvatar,
          )
        else
          PersonSyncAvatar(
            firstName: member.firstName,
            lastName: member.lastName,
            personId: member.id,
            sync: row.sync,
            size: AppDimensions.hrPresRegAvatar,
          ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text.rich(
                    TextSpan(
                      text: PersonNameFormat.family(
                        lastName: member.lastName,
                        surname: member.middleName,
                      ),
                      children: [
                        TextSpan(
                          text: ' ${PersonNameFormat.given(member.firstName)}',
                          style: name.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    style: name,
                  ),
                  if (row.isHourly) const StaffHourlyBadge(),
                ],
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  Text(
                    row.hasContract
                        ? member.jobTitle ?? ''
                        : l10n.hrPresRegNoContract,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                  if (came) ...[
                    _TimeLink(
                      icon: Icons.login_rounded,
                      time: record?.arrival,
                      empty: l10n.presenceMarkArrival,
                      action: l10n.hrPresRegFixTime,
                      onTap: () => unawaited(gestures.editArrival()),
                    ),
                    _TimeLink(
                      icon: Icons.logout_rounded,
                      time: record?.departure,
                      empty: l10n.hrPresRegAddDeparture,
                      action: l10n.hrPresRegDeparture,
                      onTap: () => unawaited(gestures.editDeparture()),
                    ),
                  ],
                  if (came && row.isHourly)
                    SizedBox(
                      width: AppDimensions.hrPresRegHoursStepper,
                      child: StaffHoursStepper(
                        minutes: record?.workedMinutes,
                        onStep: gestures.adjustHours,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detail(
    BuildContext context,
    AppLocalizations l10n,
    RegisterGestures gestures,
  ) {
    final record = row.record;
    final justification = record?.justification;
    final text = switch (row.status) {
      PresenceStatus.none => l10n.hrPresRegNotMarked,
      PresenceStatus.present => l10n.hrPresRegOnTime,
      PresenceStatus.late => l10n.hrPresRegLatePlus(record?.lateMinutes ?? 0),
      PresenceStatus.absent =>
        justification == null ? l10n.hrPresRegRowUnjustified : '',
    };
    final incident = row.status.isIncident;
    final tone = PresenceTone.of(row.status);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (text.isNotEmpty)
          Text(
            text,
            style: AppTypography.bodySmall.copyWith(
              color: incident ? tone.ink : AppColors.textMutedAa,
              fontWeight: incident ? FontWeight.w600 : null,
            ),
          ),
        if (justification != null)
          Text(
            l10n.hrPresRegRowJustified(
              StaffAttendanceLabels.reason(l10n, justification.reason),
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.presenceMarkPresentInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        if (incident && gestures.canWrite)
          OutlinedButton(
            onPressed: () => unawaited(gestures.justify()),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              foregroundColor: AppColors.financeInk,
              textStyle: AppTypography.labelMedium,
              side: const BorderSide(color: AppColors.border),
              shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
            ),
            child: Text(l10n.hrPresRegJustify),
          ),
        PresenceRetryButton(
          row: row.presenceView(l10n),
          onRetry: gestures.retry,
        ),
      ],
    );
  }
}

/// Une heure sous le nom : petite à lire, 48 dp à toucher.
class _TimeLink extends StatelessWidget {
  final IconData icon;
  final ClockTime? time;
  final String empty;
  final String action;
  final VoidCallback onTap;

  const _TimeLink({
    required this.icon,
    required this.time,
    required this.empty,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final known = time != null;
    final color = known ? AppColors.textSecondary : AppColors.textMutedAa;
    return Tooltip(
      message: action,
      child: Semantics(
        button: true,
        label: '$action ${time?.wire ?? ''}',
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brSm,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: TapTargetHeight.of(context),
              minWidth: AppDimensions.minTouchTarget,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              // L'heure se lit contre le nom ; sa zone d'appui descend.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: AppSpacing.md, color: color),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  time?.wire ?? empty,
                  style: AppTypography.bodySmall.copyWith(
                    color: color,
                    fontWeight: known ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
