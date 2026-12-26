import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que disent les pastilles des avatars. L'échec n'y figure que s'il y en a
/// un à l'écran.
class HrSyncLegend extends StatelessWidget {
  final bool showFailed;

  /// Un envoi est en cours : la roue des pastilles s'explique aussi.
  final bool showSending;

  /// Les mots des pastilles d'envoi (« Sur la tablette · Synchronisé »), ce
  /// qui attend d'abord. Faux par défaut.
  final bool asPills;

  const HrSyncLegend({
    super.key,
    this.asPills = false,
    this.showFailed = false,
    this.showSending = false,
  });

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
          if (asPills) RecordSyncState.pending,
          RecordSyncState.synced,
          if (!asPills) RecordSyncState.pending,
          if (showFailed) RecordSyncState.failed,
        ])
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              RecordSyncDot(state: state),
              const SizedBox(width: AppSpacing.tight),
              Text(
                asPills
                    ? RecordSyncPill.label(l10n, state)
                    : labelOf(l10n, state),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        if (showSending)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.sync_rounded,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.hrSyncSendingInk,
              ),
              const SizedBox(width: AppSpacing.tight),
              Text(
                l10n.hrFileLegendSending,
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
