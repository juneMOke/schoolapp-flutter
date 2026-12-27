import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/attendance/register/staff_register_actions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau vert d'un jour validé : qui, quand, combien, où en est l'envoi,
/// et « Rouvrir » — absent d'un mois clos ou sans le droit d'écrire.
class RegisterValidatedBar extends StatelessWidget {
  final StaffDayRegister register;
  final StaffAttendanceLock lock;
  final bool monthClosed;

  const RegisterValidatedBar({
    super.key,
    required this.register,
    required this.lock,
    required this.monthClosed,
  });

  @override
  Widget build(BuildContext context) => PermissionAware(builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final when = PresenceLabels.moment(
      MaterialLocalizations.of(context),
      lock.lockedAt,
    );
    final by = lock.lockedByName;
    final details = [
      if (by != null && when != null)
        l10n.presenceMarkValidatedBy(by, when)
      else
        ?when,
      // Un jour validé compte présents ceux qu'on n'a pas pointés.
      l10n.hrPresRegValidatedCounts(
        register.count(PresenceStatus.present) +
            register.count(PresenceStatus.none),
        register.count(PresenceStatus.late),
        register.count(PresenceStatus.absent),
      ),
    ].join(' · ');
    final mayReopen =
        !monthClosed &&
        PermissionGate.allowsAccess(context, kStaffAttendanceWriteAccess);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.presenceMarkPresentSoft,
        borderRadius: AppRadius.brCard,
        border: Border.all(color: AppColors.presenceMarkPresentBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final heading = Row(
            children: [
              Container(
                width: AppDimensions.hrPresRegAvatar,
                height: AppDimensions.hrPresRegAvatar,
                decoration: const BoxDecoration(
                  color: AppColors.presenceMarkPresent,
                  borderRadius: AppRadius.brMd,
                ),
                child: const Icon(
                  Icons.task_outlined,
                  color: AppColors.textOnDark,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.staffAttendanceValidatedTitle,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.presenceMarkPresentInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      details,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final trailing = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RecordSyncPill(state: lock.syncState),
              if (mayReopen) ...[
                const SizedBox(width: AppSpacing.md),
                OutlinedButton.icon(
                  onPressed: StaffRegisterActions(context).reopen,
                  icon: const Icon(Icons.lock_open, size: AppSpacing.lg),
                  label: Text(l10n.presenceMarkReopen),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    backgroundColor: AppColors.surfaceRaised,
                    foregroundColor: AppColors.financeInk,
                    side: const BorderSide(color: AppColors.borderStrong),
                    shape: const StadiumBorder(),
                  ),
                ),
              ],
            ],
          );
          if (constraints.maxWidth < AppBreakpoints.hrRegisterValidatedRowMin) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [heading, trailing],
            );
          }
          return Row(
            children: [
              Expanded(child: heading),
              const SizedBox(width: AppSpacing.md),
              trailing,
            ],
          );
        },
      ),
    );
  }
}
