import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le point après le statut : orange, encore sur la tablette ; rouge, refusé
/// par le serveur. Rien quand le pointage est au serveur.
class RegisterSyncDot extends StatelessWidget {
  final StaffDayRow row;

  const RegisterSyncDot({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final record = row.record;
    if (record == null || row.sync == RecordSyncState.synced) {
      return const SizedBox.shrink();
    }
    final failed = row.sync == RecordSyncState.failed;
    final label = failed
        ? StaffAttendanceLabels.refusal(l10n, record)
        : l10n.hrPresRegOnTablet;
    return Tooltip(
      message: label,
      child: Semantics(
        label: label,
        child: Container(
          margin: const EdgeInsets.only(left: AppSpacing.tight),
          width: AppDimensions.hrPresRegSyncDot,
          height: AppDimensions.hrPresRegSyncDot,
          decoration: BoxDecoration(
            color: failed
                ? AppColors.presenceMarkAbsent
                : AppColors.presenceMarkLate,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// « Refusé : jour déjà validé — Réessayer » sous un pointage que le serveur a
/// refusé ; rien sinon.
class RegisterRetryLine extends StatelessWidget {
  final StaffDayRow row;
  final VoidCallback onRetry;

  const RegisterRetryLine({
    super.key,
    required this.row,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final record = row.record;
    if (record == null || row.sync != RecordSyncState.failed) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh, size: AppSpacing.lg),
        label: Text(
          l10n.presenceMarkRetryTooltip(
            StaffAttendanceLabels.refusal(l10n, record),
          ),
        ),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.presenceMarkAbsentInk,
          textStyle: AppTypography.labelMedium,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
      ),
    );
  }
}
