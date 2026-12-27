import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_list_detail.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_time_link.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/status_segment.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_display_name.dart';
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
    final detail = RegisterListDetail(row: row, gestures: gestures);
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
                    RegisterTimeLink(
                      icon: Icons.login_rounded,
                      time: record?.arrival,
                      empty: l10n.presenceMarkArrival,
                      action: l10n.hrPresRegFixTime,
                      onTap: () => unawaited(gestures.editArrival()),
                    ),
                    RegisterTimeLink(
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
}
