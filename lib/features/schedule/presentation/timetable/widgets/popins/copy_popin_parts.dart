import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_copy.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bilan d'une copie, en trois tuiles : reprises, conflits, sans équivalent.
class CopyBalance extends StatelessWidget {
  final TimetableCopyResult result;

  const CopyBalance({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            _Tile(
              icon: Icons.check_circle_outline_rounded,
              count: result.taken,
              label: l10n.agdTtCopyTaken(result.taken),
              ink: AppColors.vertSavane,
              background: AppColors.feeStatusPaidSoft,
            ),
            _Tile(
              icon: Icons.block_rounded,
              count: result.conflicts,
              label: l10n.agdTtCopyConflicts(result.conflicts),
              ink: AppColors.error,
              background: AppColors.agdTtConflictSurface,
            ),
            _Tile(
              icon: Icons.info_outline_rounded,
              count: result.noEquivalent,
              label: l10n.agdTtCopyNoMatch,
              ink: AppColors.textMuted,
              background: AppColors.surfaceAlt,
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color ink;
  final Color background;

  const _Tile({
    required this.icon,
    required this.count,
    required this.label,
    required this.ink,
    required this.background,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.brMd,
        ),
        child: Column(
          children: [
            Icon(icon, size: AppDimensions.agendaTileIcon, color: ink),
            Text(
              '$count',
              style: AppTypography.titleMedium.copyWith(color: ink),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
