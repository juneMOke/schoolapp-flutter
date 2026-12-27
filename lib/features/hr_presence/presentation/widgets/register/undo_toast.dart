import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_attendance_notice.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/staff_attendance_notices.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'annonce d'un geste du registre. Un pointage porte « Annuler » pendant
/// 4,5 s ; tout le reste garde l'annonce commune du Pointage.
void showRegisterNotice(BuildContext context, StaffAttendanceNotice notice) {
  final l10n = AppLocalizations.of(context)!;
  final name = notice.name ?? '';
  final said = switch (notice.kind) {
    StaffAttendanceNoticeKind.markedPresent => (
      PresenceStatus.present,
      l10n.hrPresRegToastPresent(name),
    ),
    StaffAttendanceNoticeKind.markedLate => (
      PresenceStatus.late,
      l10n.hrPresRegToastLate(name),
    ),
    StaffAttendanceNoticeKind.markedAbsent => (
      PresenceStatus.absent,
      l10n.hrPresRegToastAbsent(name),
    ),
    StaffAttendanceNoticeKind.cleared => (
      PresenceStatus.none,
      l10n.hrPresRegToastCleared(name),
    ),
    StaffAttendanceNoticeKind.remainingMarked => (
      PresenceStatus.present,
      l10n.staffAttendanceToastRemaining(notice.count ?? 0),
    ),
    _ => null,
  };
  if (said == null || notice.before.isEmpty) {
    return showStaffAttendanceNotice(context, notice);
  }
  final (status, title) = said;
  final cubit = context.read<StaffAttendanceCubit>();
  final time = notice.time;
  final screen = MediaQuery.sizeOf(context).width - 2 * AppSpacing.lg;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        width: screen.clamp(0.0, AppDimensions.hrPresRegToastWidth),
        duration: AppDimensions.hrPresRegToastDuration,
        persist: false,
        backgroundColor: AppColors.financeInk,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brCard),
        content: _ToastText(
          status: status,
          title: title,
          detail: time == null ? null : l10n.hrPresRegToastArrivedAt(time.wire),
        ),
        action: SnackBarAction(
          label: l10n.hrPresRegToastUndo,
          textColor: AppColors.orDoux,
          onPressed: () {
            final snapshot = cubit.state.snapshot;
            unawaited(
              // Le message survit au registre : quitté, « Annuler » écrit
              // encore, sans écran à relire.
              cubit.isClosed
                  ? cubit.commands.undo(snapshot, notice)
                  : cubit.perform(
                      (c) => c.undo(cubit.state.snapshot, notice),
                      day: notice.before.first.workDate,
                    ),
            );
          },
        ),
      ),
    );
}

class _ToastText extends StatelessWidget {
  final PresenceStatus status;
  final String title;
  final String? detail;

  const _ToastText({
    required this.status,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final tone = PresenceTone.of(status);
    return Row(
      children: [
        Container(
          width: AppDimensions.hrPresRegAvatarSmall,
          height: AppDimensions.hrPresRegAvatarSmall,
          decoration: BoxDecoration(color: tone.color, shape: BoxShape.circle),
          child: Icon(
            tone.icon,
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
                title,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textOnDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (detail case final line?)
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
