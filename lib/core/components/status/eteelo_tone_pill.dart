import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Pastille d'une liste : fond doux, encre accentuée, bord léger, icône puis
/// libellé — le dessin des listes nominatives (Inscriptions, Frais scolaires). Le
/// libellé est toujours écrit : la couleur ne fait que l'appuyer.
class EteeloTonePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color ink;
  final Color soft;

  /// Lignes du libellé avant les points de suspension : 1 — le défaut — pour
  /// une pastille de statut courte ; davantage pour un libellé qui ne doit
  /// pas perdre sa fin (« Scolarité · acompte ») dans une carte étroite.
  final int maxLines;

  const EteeloTonePill({
    super.key,
    required this.icon,
    required this.label,
    required this.ink,
    required this.soft,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.chipPaddingH,
      vertical: AppDimensions.chipPaddingV,
    ),
    decoration: BoxDecoration(
      color: soft,
      borderRadius: BorderRadius.circular(AppDimensions.tonePillRadius),
      border: Border.all(color: ink.withValues(alpha: 0.2)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppDimensions.tonePillIconSize, color: ink),
        const SizedBox(width: AppDimensions.spacingXS),
        Flexible(
          child: Text(
            label,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.badge.copyWith(color: ink),
          ),
        ),
      ],
    ),
  );
}
