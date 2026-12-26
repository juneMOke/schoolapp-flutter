import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que disent les pastilles des avatars. L'échec n'y figure que s'il y en a
/// un à l'écran.
class HrSyncLegend extends StatelessWidget {
  final bool showFailed;

  const HrSyncLegend({super.key, this.showFailed = false});

  static String labelOf(AppLocalizations l10n, RecordSyncState state) =>
      switch (state) {
        RecordSyncState.synced => l10n.hrLegendSynced,
        RecordSyncState.pending => l10n.hrLegendPending,
        RecordSyncState.failed => l10n.hrLegendFailed,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final state in [
          RecordSyncState.synced,
          RecordSyncState.pending,
          if (showFailed) RecordSyncState.failed,
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RecordSyncDot(state: state),
              const SizedBox(width: AppSpacing.tight),
              Text(
                labelOf(l10n, state),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
