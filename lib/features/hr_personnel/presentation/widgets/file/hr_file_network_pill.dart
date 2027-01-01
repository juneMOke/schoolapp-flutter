import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le réseau, et ce qui attend de partir. Toucher la pastille montre les
/// agents en attente ; sans rien en attente, elle ne fait qu'informer.
class HrFileNetworkPill extends StatelessWidget {
  final bool online;

  /// Les agents dont quelque chose n'est pas au serveur.
  final int pending;

  /// Parmi eux, ceux que le serveur a refusés : dits au lecteur d'écran, pour
  /// qui cette pastille est la seule annonce de la page.
  final int failed;
  final bool selected;
  final VoidCallback? onTap;

  const HrFileNetworkPill({
    super.key,
    required this.online,
    required this.pending,
    this.failed = 0,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (Color fill, Color ink, Color badge) = online
        ? (
            AppColors.hrSyncDoneSoft,
            AppColors.hrSyncDoneInk,
            AppColors.bleuArdoise,
          )
        : (
            AppColors.hrSyncPendingSoft,
            AppColors.hrSyncPendingInk,
            AppColors.hrSyncPendingInk,
          );
    final state = online ? l10n.hrFileOnline : l10n.hrFileOffline;
    // Rien en attente, mais le filtre posé : il doit pouvoir se retirer.
    final active = pending > 0 || selected;
    return Semantics(
      container: true,
      liveRegion: true,
      button: active,
      selected: active ? selected : null,
      label: [
        state,
        if (pending > 0) l10n.hrFilePending(pending),
        if (failed > 0) l10n.hrFileFailedCount(failed),
      ].join(', '),
      hint: active ? l10n.hrFilePendingShow : null,
      onTap: active ? onTap : null,
      excludeSemantics: true,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brPill,
          side: selected
              ? const BorderSide(
                  color: AppColors.orDoux,
                  width: AppDimensions.motionFocusRing,
                )
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: active ? onTap : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    online ? Icons.cloud_done_outlined : Icons.wifi_off_rounded,
                    size: AppDimensions.detailMiniIconSize,
                    color: ink,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Flexible(
                    child: Text(
                      state,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMedium.copyWith(color: ink),
                    ),
                  ),
                  if (pending > 0) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Flexible(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: badge,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs / 2,
                          ),
                          child: Text(
                            l10n.hrFilePending(pending),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelSmall.copyWith(
                              color: AppColors.textOnDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
