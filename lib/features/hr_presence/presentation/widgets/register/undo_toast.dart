import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/components/status/sync_status_cubit.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_notice_text.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/staff_attendance_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'annonce d'un geste du registre. Un pointage porte « Annuler » pendant
/// 4,5 s ; les refus et les pannes gardent l'annonce commune du Pointage.
void showRegisterNotice(BuildContext context, StaffAttendanceNotice notice) {
  final l10n = AppLocalizations.of(context)!;
  final said = RegisterNoticeText.of(l10n, notice, online: _online(context));
  if (said == null) return showStaffAttendanceNotice(context, notice);
  final cubit = context.read<StaffAttendanceCubit>();
  final screen = MediaQuery.sizeOf(context).width - 2 * AppSpacing.lg;
  ScaffoldMessenger.of(context)
    // Tout ce qui attendait : pointer vite plusieurs agents doit laisser
    // « Annuler » sur le dernier.
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: screen.clamp(0.0, AppDimensions.hrPresRegToastWidth),
        duration: AppDimensions.hrPresRegToastDuration,
        persist: false,
        backgroundColor: AppColors.financeInk,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brCard),
        content: _ToastText(said),
        action: notice.before.isEmpty
            ? null
            : SnackBarAction(
                label: l10n.hrPresRegToastUndo,
                backgroundColor: AppColors.orDoux,
                textColor: AppColors.financeInk,
                onPressed: () => _undo(cubit, notice),
              ),
      ),
    );
}

void _undo(StaffAttendanceCubit cubit, StaffAttendanceNotice notice) =>
    unawaited(
      // Le message survit au registre : quitté, « Annuler » écrit encore, sans
      // écran à relire.
      cubit.isClosed
          ? cubit.commands.undo(cubit.state.snapshot, notice)
          : cubit.perform(
              (c) => c.undo(cubit.state.snapshot, notice),
              day: notice.before.first.workDate,
            ),
    );

/// L'envoi part-il maintenant ? Hors de la coquille (tests), oui.
bool _online(BuildContext context) {
  try {
    final status = context.read<SyncStatusCubit>().state.status;
    return status != SyncStatus.offline && status != SyncStatus.authRequired;
  } on ProviderNotFoundException {
    return true;
  }
}

class _ToastText extends StatelessWidget {
  final RegisterNoticeText said;

  const _ToastText(this.said);

  @override
  Widget build(BuildContext context) {
    final tone = PresenceTone.of(said.status);
    return Row(
      children: [
        Container(
          width: AppDimensions.hrPresRegAvatarSmall,
          height: AppDimensions.hrPresRegAvatarSmall,
          decoration: BoxDecoration(color: tone.color, shape: BoxShape.circle),
          child: Icon(
            said.status == PresenceStatus.present ? Icons.check : tone.icon,
            size: AppSpacing.lg,
            color: AppColors.textOnDark,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                said.title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (said.detail case final line?)
                Text(
                  line,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
