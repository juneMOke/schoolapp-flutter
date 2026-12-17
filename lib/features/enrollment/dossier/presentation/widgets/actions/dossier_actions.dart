import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/actions/dossier_class_change.dart';

/// Les gestes du dossier, déjà filtrés par les droits : un geste `null` n'est
/// pas offert (bouton absent). Le lot « modification » branche [onEdit] et
/// [onEditAll] ; les lots fiche et désactivation, les leurs.
class DossierActions {
  /// « Modifier » / « Ajouter » d'une section, pointillé d'une section vide
  /// (I1, I4) — `enrollment.write`.
  final ValueChanged<DossierSection>? onEdit;

  /// « Modifier le dossier » (I3) — `enrollment.write`.
  final VoidCallback? onEditAll;

  /// Ligne de « À compléter » (I4, M6) : défile puis ouvre la section.
  final ValueChanged<DossierGap>? onGap;

  /// « Fiche d'inscription » (I6) — `editique.write` + `enrollment.read`.
  final VoidCallback? onPrint;

  /// « Désactiver l'élève » (I7) — `enrollment.suspend`.
  final VoidCallback? onDeactivate;

  /// « Réactiver » du bandeau (Q5) — `enrollment.suspend`.
  final VoidCallback? onReactivate;

  /// Ouvrir une pièce fournie (G6).
  final ValueChanged<DossierAttachment>? onOpenAttachment;

  /// « Réessayer » sous « Barème non disponible ».
  final VoidCallback? onRetryFees;

  /// « Changer de classe » (G3, Q7) — `enrollment.level.correct` ; `null`
  /// sans le droit ou sans classe au dossier.
  final DossierClassChange? classChange;

  /// Une modification est ouverte : « Modifier le dossier » reste visible
  /// mais pâli et inactif (maquette 16).
  final bool editing;

  const DossierActions({
    this.onEdit,
    this.onEditAll,
    this.onGap,
    this.onPrint,
    this.onDeactivate,
    this.onReactivate,
    this.onOpenAttachment,
    this.onRetryFees,
    this.classChange,
    this.editing = false,
  });
}

/// Bouton contour du dossier (Fiche, Désactiver) : pilule claire, encre
/// bleu profond, 48 dp. Sans [label] : l'icône seule (barre téléphone).
class DossierOutlineButton extends StatelessWidget {
  final String? label;
  final String semanticLabel;
  final IconData icon;

  /// `null` : bouton éteint (une correction de classe en cours).
  final VoidCallback? onTap;

  const DossierOutlineButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final style = OutlinedButton.styleFrom(
      foregroundColor: AppColors.bleuProfond,
      backgroundColor: AppColors.surfaceRaised,
      minimumSize: const Size(
        AppDimensions.minTouchTarget,
        AppDimensions.minTouchTarget,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: label == null ? 0 : AppSpacing.lg,
      ),
      textStyle: AppTypography.labelLarge,
      side: const BorderSide(color: AppColors.borderStrong),
      shape: label == null ? const CircleBorder() : const StadiumBorder(),
    );
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: label == null
          ? OutlinedButton(
              onPressed: onTap,
              style: style,
              child: Icon(icon, size: PdDim.sectionGlyph),
            )
          : OutlinedButton.icon(
              onPressed: onTap,
              style: style,
              icon: Icon(icon, size: PdDim.sectionGlyph),
              label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
    );
  }
}
