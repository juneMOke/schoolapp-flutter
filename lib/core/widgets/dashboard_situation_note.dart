import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Situation à 14:03 » — l'heure à laquelle **le serveur** a calculé les
/// chiffres d'un tableau de bord en ligne (`generatedAt` / `situationAt`).
///
/// Règle commune des tableaux de bord serveur : on affiche leurs chiffres
/// seuls, datés, sans rien y ajouter de local. Un calcul d'un autre jour
/// porte sa date (« Situation au 4 déc. 2026 à 18:10 »).
///
/// [onRefresh], s'il est donné, ajoute un bouton « Actualiser » (cible
/// ≥ 48 dp) : les chiffres ne bougent pas d'eux-mêmes.
class DashboardSituationNote extends StatelessWidget {
  final DateTime at;
  final VoidCallback? onRefresh;

  /// L'horloge de l'appareil, pour dire si le calcul date d'aujourd'hui.
  final DateTime Function() now;

  const DashboardSituationNote({
    super.key,
    required this.at,
    this.onRefresh,
    this.now = DateTime.now,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final material = MaterialLocalizations.of(context);
    final local = at.toLocal();
    final today = now();
    final time = material.formatTimeOfDay(
      TimeOfDay.fromDateTime(local),
      alwaysUse24HourFormat: true,
    );
    final sameDay =
        local.year == today.year &&
        local.month == today.month &&
        local.day == today.day;
    final text = sameDay
        ? l10n.dashboardSituationAt(time)
        : l10n.dashboardSituationAtDate(material.formatMediumDate(local), time);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.schedule,
          size: AppDimensions.detailMiniIconSize,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: AppDimensions.spacingXS),
        Flexible(
          child: Text(
            text,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
        if (onRefresh != null)
          IconButton(
            tooltip: l10n.dashboardRefresh,
            onPressed: onRefresh,
            icon: const Icon(
              Icons.refresh,
              size: AppDimensions.detailMiniIconSize,
            ),
            color: AppColors.textMuted,
            constraints: const BoxConstraints(
              minWidth: AppDimensions.minTouchTarget,
              minHeight: AppDimensions.minTouchTarget,
            ),
          ),
      ],
    );
  }
}
