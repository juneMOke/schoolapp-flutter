import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_register_day_actions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_day_parts.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les flèches, le jour (qui ouvre le calendrier) et le retour à aujourd'hui.
/// Pendant le chargement, le jour se lit sans se changer.
class RegisterDayNavigation extends StatelessWidget {
  final StaffAttendanceState state;
  final PresenceRegisterDayActions days;
  final bool narrow;

  const RegisterDayNavigation({
    super.key,
    required this.state,
    required this.days,
    required this.narrow,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final loading = state.load == StaffAttendanceLoad.loading;
    final today = OutlinedButton(
      onPressed: loading ? null : days.goToday,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.kubaBannerOn,
        backgroundColor: AppColors.kubaBannerTile,
        textStyle: AppTypography.labelMedium,
        side: const BorderSide(color: AppColors.kubaBannerOnFaint),
        shape: const StadiumBorder(),
        minimumSize: const Size(0, AppDimensions.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      child: Text(l10n.presenceMarkGoToday),
    );
    return Row(
      // Sur téléphone, la date passe à la ligne entre les deux flèches, qui
      // restent toujours à l'écran.
      mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
      children: [
        RegisterBannerButton(
          icon: Icons.chevron_left,
          tooltip: l10n.presenceMarkPreviousDay,
          onPressed: !loading && state.canStepBack
              ? () => days.stepDay(-1)
              : null,
        ),
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          fit: narrow ? FlexFit.tight : FlexFit.loose,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              KubaBannerOvertitle(
                state.isToday
                    ? l10n.staffAttendanceEyebrowToday
                    : l10n.staffAttendanceEyebrowPast,
              ),
              RegisterDayButton(
                day: state.day,
                onPick: loading ? null : () => unawaited(days.pickDay()),
              ),
              if (narrow && !state.isToday) today,
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.tight),
        RegisterBannerButton(
          icon: Icons.chevron_right,
          tooltip: l10n.presenceMarkNextDay,
          onPressed: loading || state.isToday ? null : () => days.stepDay(1),
        ),
        if (!narrow && !state.isToday) ...[
          const SizedBox(width: AppSpacing.tight),
          today,
        ],
      ],
    );
  }
}
