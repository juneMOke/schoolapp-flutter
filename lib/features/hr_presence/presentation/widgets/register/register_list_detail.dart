import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/presence/presentation/widgets/presence_row_controls.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/register/register_gestures.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_attendance_labels.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_presence_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le retard et la justification d'un agent de la liste, avec « Justifier »
/// et, sur un envoi refusé, « Réessayer ».
class RegisterListDetail extends StatelessWidget {
  final StaffDayRow row;
  final RegisterGestures gestures;

  const RegisterListDetail({
    super.key,
    required this.row,
    required this.gestures,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
