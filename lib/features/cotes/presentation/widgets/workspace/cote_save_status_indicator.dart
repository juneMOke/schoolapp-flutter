import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/bloc/cote_save_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'état de l'enregistrement. Seuls « enregistré » et « échec » s'annoncent au
/// lecteur d'écran : le reste passerait à chaque frappe.
class CoteSaveStatusIndicator extends StatelessWidget {
  final CoteSaveStatus status;
  final VoidCallback onRetry;

  /// Posé sur le bandeau sombre : des encres claires.
  final bool onDark;

  /// L'icône seule, le texte en info-bulle (barre du cours au téléphone).
  final bool iconOnly;

  /// Faux pour le second exemplaire de la page : une seule annonce.
  final bool announce;

  const CoteSaveStatusIndicator({
    super.key,
    required this.status,
    required this.onRetry,
    this.onDark = false,
    this.iconOnly = false,
    this.announce = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final saved = onDark ? AppColors.resultsBannerSaved : AppColors.vertSavane;
    final muted = onDark
        ? AppColors.kubaBannerOnMuted
        : AppColors.textSecondary;
    final warning = onDark
        ? AppColors.resultsBannerWarning
        : AppColors.warningInk;
    final danger = onDark ? AppColors.resultsBannerDanger : AppColors.error;
    final (IconData icon, Color color, String label) = switch (status) {
      CoteSaveIdle() => (
        Icons.cloud_done_outlined,
        saved,
        l10n.coteBandSaveIdle,
      ),
      CoteSaving() => (Icons.sync_rounded, muted, l10n.coteSaving),
      CoteSaved(:final atMs) => (
        Icons.cloud_done_outlined,
        saved,
        l10n.coteSavedAt(_time(context, atMs)),
      ),
      CoteSaveOffline(:final pending) => (
        Icons.cloud_off_outlined,
        warning,
        l10n.coteSaveOffline(pending),
      ),
      CoteSaveFailed(:final sessionExpired) => (
        Icons.error_outline_rounded,
        danger,
        sessionExpired ? l10n.coteSaveSessionExpired : l10n.coteSaveFailed,
      ),
    };
    final failed = status is CoteSaveFailed;
    final announced = failed || status is CoteSaved;
    if (iconOnly) {
      return Tooltip(
        message: label,
        child: _animated(
          Icon(icon, size: AppDimensions.detailMiniIconSize, color: color),
        ),
      );
    }
    final retryable = failed && !(status as CoteSaveFailed).sessionExpired;
    return Semantics(
      liveRegion: announce && announced,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _animated(
            Icon(icon, size: AppDimensions.coteInlineIconSize, color: color),
          ),
          const SizedBox(width: AppSpacing.tight),
          Flexible(
            child: Text(
              label,
              style: AppTypography.resultsBannerText.copyWith(color: color),
            ),
          ),
          if (retryable)
            TextButton(
              onPressed: onRetry,
              style: onDark
                  ? TextButton.styleFrom(
                      foregroundColor: AppColors.kubaBannerOn,
                    )
                  : null,
              child: Text(l10n.coteSaveRetry),
            ),
        ],
      ),
    );
  }

  String _time(BuildContext context, int atMs) {
    final at = DateTime.fromMillisecondsSinceEpoch(atMs);
    return MaterialLocalizations.of(
      context,
    ).formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: true);
  }

  /// L'icône tourne pendant l'envoi ; le nuage coché saute à chaque
  /// enregistrement (§4.7).
  Widget _animated(Widget icon) => switch (status) {
    CoteSaving() => ResultsSpin(child: icon),
    CoteSaved(:final atMs) => ResultsPop(key: ValueKey(atMs), child: icon),
    _ => icon,
  };
}
