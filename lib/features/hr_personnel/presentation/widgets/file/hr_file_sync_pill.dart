import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en est la fiche d'un agent, en toutes lettres : « Sur la tablette »,
/// « Envoi… » (roue), « Synchronisé », « Échec d'envoi ».
class HrFileSyncPill extends StatelessWidget {
  final RecordSyncState state;

  /// Un envoi est en cours : ce qui attend est en train de partir.
  final bool sending;

  /// « Synchro » au lieu de « Synchronisé », sur une carte.
  final bool short;

  const HrFileSyncPill({
    super.key,
    required this.state,
    required this.sending,
    this.short = false,
  });

  bool get _leaving => sending && state == RecordSyncState.pending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (Color soft, Color ink) = _leaving
        ? (AppColors.hrSyncSendingSoft, AppColors.hrSyncSendingInk)
        : switch (state) {
            RecordSyncState.synced => (
              AppColors.hrSyncDoneSoft,
              AppColors.hrSyncDoneInk,
            ),
            RecordSyncState.pending => (
              AppColors.hrSyncPendingSoft,
              AppColors.hrSyncPendingInk,
            ),
            RecordSyncState.failed => (
              AppColors.hrSyncFailedSoft,
              AppColors.error,
            ),
          };
    final text = _leaving
        ? l10n.hrFileSending
        : short && state == RecordSyncState.synced
        ? l10n.hrFileSyncShort
        : RecordSyncPill.label(l10n, state);
    // Le changement d'état s'annonce : il arrive sans geste.
    return Semantics(
      liveRegion: state != RecordSyncState.synced,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: soft,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: ink.withValues(alpha: _edgeAlpha)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs / 2,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_leaving)
                ResultsSpin(
                  child: Icon(
                    Icons.sync_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: ink,
                  ),
                )
              else
                RecordSyncDot(state: state),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text(
                  text,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelSmall.copyWith(color: ink),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const double _edgeAlpha = 0.3;
}

/// « Réessayer » : remet en file les envois refusés d'un agent, sans ouvrir sa
/// fiche.
class HrFileResendButton extends StatelessWidget {
  final String name;
  final VoidCallback onPressed;

  const HrFileResendButton({
    super.key,
    required this.name,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.hrFileResendA11y(name),
      onTap: onPressed,
      excludeSemantics: true,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.error,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          textStyle: AppTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        icon: const Icon(
          Icons.refresh_rounded,
          size: AppDimensions.detailMiniIconSize,
        ),
        label: Text(l10n.staffErrorRetry),
      ),
    );
  }
}
