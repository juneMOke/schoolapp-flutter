import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pièces communes de la vue dossier (spec Détail de l'élève §4.6), au
/// dessin de la Fiche d'inscription : section numérotée, bouton « Modifier »,
/// étiquette « À compléter », grille libellé / valeur.

/// Sous 620 de fenêtre, la feuille passe en mise en page étroite (§4.1).
bool studentFileIsNarrow(BuildContext context) =>
    MediaQuery.sizeOf(context).width <
    AppBreakpoints.enrollmentDossierNarrowMax;

/// Libellé en petites capitales grises, au-dessus d'une valeur.
TextStyle studentFileLabelStyle() => AppTypography.labelSmall.copyWith(
  color: AppColors.textMuted,
  letterSpacing: AppDimensions.dossierLabelLetterSpacing,
);

/// Valeur en gras, sous son libellé.
TextStyle studentFileValueStyle() => AppTypography.bodyMedium.copyWith(
  color: AppColors.textPrimary,
  fontWeight: FontWeight.w700,
);

/// Une section numérotée : pastille bleue, titre en capitales espacées, à
/// droite l'action (« Modifier », « Ajouter »), puis le contenu ; un filet
/// la sépare de la suivante.
class StudentFileSection extends StatelessWidget {
  final int number;
  final String title;
  final bool hasGap;
  final Widget? action;
  final Widget child;
  final bool last;

  const StudentFileSection({
    super.key,
    required this.number,
    required this.title,
    required this.child,
    this.hasGap = false,
    this.action,
    this.last = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppDimensions.dossierSectionBadge,
                height: AppDimensions.dossierSectionBadge,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.bleuProfond,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textOnDark,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Semantics(
                        header: true,
                        child: Text(
                          title.toUpperCase(),
                          style: AppTypography.labelMedium.copyWith(
                            color: AppColors.bleuProfond,
                            fontWeight: FontWeight.w700,
                            letterSpacing:
                                AppDimensions.dossierTitleLetterSpacing,
                          ),
                        ),
                      ),
                    ),
                    if (hasGap) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Tooltip(
                        message: l10n.studentFileSectionHasGap,
                        child: Container(
                          width: AppSpacing.sm,
                          height: AppSpacing.sm,
                          decoration: const BoxDecoration(
                            color: AppColors.warning,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ?action,
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

/// Bouton contour « Modifier » d'une section : 32 de haut à l'œil, 48 au
/// doigt.
class StudentFileEditButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final String? semanticLabel;
  final IconData icon;

  const StudentFileEditButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.semanticLabel,
    this.icon = Icons.edit_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: AppDimensions.dossierEditIcon),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.bleuProfond,
        backgroundColor: AppColors.surface,
        side: const BorderSide(color: AppColors.border),
        shape: const StadiumBorder(),
        textStyle: AppTypography.labelMedium.copyWith(
          fontWeight: FontWeight.w600,
        ),
        minimumSize: const Size(0, AppDimensions.dossierEditButtonHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
    final semantic = semanticLabel;
    return semantic == null
        ? button
        : Semantics(label: semantic, excludeSemantics: true, child: button);
  }
}

/// Étiquette « À compléter » (bordure terre cuite, capitales). Cliquable
/// quand [onTap] mène à l'étape du manque (V9).
class StudentFileToCompleteTag extends StatelessWidget {
  final String? label;
  final VoidCallback? onTap;

  const StudentFileToCompleteTag({super.key, this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tag = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.brSm,
        border: Border.all(color: AppColors.terreCuite),
      ),
      child: Text(
        (label ?? l10n.studentFileToComplete).toUpperCase(),
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.terreCuiteDark,
          fontWeight: FontWeight.w700,
          letterSpacing: AppDimensions.dossierLabelLetterSpacing,
        ),
      ),
    );
    final onTap = this.onTap;
    if (onTap == null) return tag;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Align(
            widthFactor: 1,
            alignment: Alignment.centerLeft,
            child: tag,
          ),
        ),
      ),
    );
  }
}
