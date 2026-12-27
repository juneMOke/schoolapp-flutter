import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/components/avatars/person_sync_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';
import 'package:school_app_flutter/core/layout/tap_target_height.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/pull_up.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_time_link.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_hourly_badge.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Agent · heures » : l'avatar cerclé du statut, le nom, puis la fonction,
/// l'arrivée et le départ sur une même ligne. Pointé ou non, la hauteur est la
/// même.
class RegisterIdentity extends StatelessWidget {
  final StaffDayRow row;
  final RegisterGestures gestures;

  const RegisterIdentity({
    super.key,
    required this.row,
    required this.gestures,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _avatar(),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Le pendant du vide que la seconde ligne garde sous elle : le nom et
            // sa ligne restent au milieu.
            const SizedBox(height: AppSpacing.sm),
            _name(),
            _details(context),
          ],
        ),
      ),
    ],
  );

  Widget _avatar() {
    final member = row.member;
    if (row.status == PresenceStatus.none) {
      return PersonAvatar(
        firstName: member.firstName,
        lastName: member.lastName,
        personId: member.id,
        size: AppDimensions.hrPresRegAvatar,
      );
    }
    return Container(
      padding: const EdgeInsets.all(AppDimensions.hrPresRegAvatarRing),
      decoration: BoxDecoration(
        color: PresenceTone.of(row.status).color,
        shape: BoxShape.circle,
      ),
      child: PersonSyncAvatar(
        firstName: member.firstName,
        lastName: member.lastName,
        personId: member.id,
        sync: row.sync,
        size:
            AppDimensions.hrPresRegAvatar -
            2 * AppDimensions.hrPresRegAvatarRing,
      ),
    );
  }

  Widget _name() {
    final member = row.member;
    final style = AppTypography.labelLarge.copyWith(
      color: AppColors.financeInk,
      fontWeight: FontWeight.w600,
    );
    return Wrap(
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
                style: style.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          style: style,
        ),
        if (row.isHourly) const StaffHourlyBadge(),
      ],
    );
  }

  Widget _details(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final job = Text(
      row.hasContract ? row.member.jobTitle ?? '' : l10n.hrPresRegNoContract,
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    );
    final record = row.record;
    final zone = TapTargetHeight.of(context);
    final text = MediaQuery.textScalerOf(context).scale(
      AppTypography.bodySmall.fontSize! * AppDimensions.hrPresRegTextLine,
    );
    return PullUp(
      overlap: math.max(0, zone - text - AppSpacing.sm),
      child: Wrap(
        spacing: AppSpacing.sm,
        children: [
          TapZoneFoot(child: job),
          if (row.status.hasArrival) ...[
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
        ],
      ),
    );
  }
}
