import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte blanche du tableau de bord v2.
class ResultsBoardCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  /// Les marges des cartes de Statistiques et Clôture : 22 au bureau, 16 au
  /// téléphone. [padding] est alors ignoré.
  final bool large;
  final Color? border;

  /// Une lueur dans le coin haut gauche.
  final Color? wash;

  const ResultsBoardCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppDimensions.rdPanelPad,
      AppDimensions.rdTabPad,
      AppDimensions.rdPanelPad,
      AppDimensions.rdPanelPad,
    ),
    this.border,
    this.wash,
    this.large = false,
  });

  static const radius = BorderRadius.all(
    Radius.circular(AppDimensions.rdCardRadius),
  );

  /// Le rayon du contenu, à l'intérieur du trait.
  static const innerRadius = BorderRadius.all(
    Radius.circular(AppDimensions.rdCardRadius - 1),
  );

  @override
  Widget build(BuildContext context) => Container(
    // Le contenu commence après le trait, comme sur la maquette.
    padding: const EdgeInsets.all(1),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      gradient: wash == null
          ? null
          : LinearGradient(
              begin: Alignment.topLeft,
              end: const Alignment(-0.3, 0.4),
              colors: [wash!, AppColors.surfaceRaised],
            ),
      borderRadius: radius,
      border: Border.all(color: border ?? AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: AppColors.rtbPanelShadow,
          blurRadius: AppDimensions.rtbPanelShadowBlur,
          offset: Offset(0, AppDimensions.rtbPanelShadowY),
        ),
      ],
    ),
    child: Padding(
      padding: !large
          ? padding
          : EdgeInsets.all(
              MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax
                  ? AppSpacing.lg
                  : AppDimensions.rdPanelPad,
            ),
      child: child,
    ),
  );
}

/// L'en-tête d'une carte : médaillon, titre, phrase, puis un filet qui
/// s'efface vers la droite.
class ResultsBoardHead extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Color ink;
  final Color soft;
  final Color line;
  final Widget? action;

  /// L'action, sous le titre quand la place manque.
  final Widget? below;

  /// L'en-tête des cartes de Statistiques et Clôture : médaillon de 38,
  /// titre de 16, sans filet.
  final bool large;

  const ResultsBoardHead({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.ink = AppColors.rdMedallionInk,
    this.soft = AppColors.rdMedallion,
    this.line = AppColors.rdMedallionBorder,
    this.action,
    this.large = false,
    this.below,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: large
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Container(
            width: large
                ? AppDimensions.rdStatMedallion
                : AppDimensions.rdMedallion,
            height: large
                ? AppDimensions.rdStatMedallion
                : AppDimensions.rdMedallion,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(
                AppDimensions.rdMedallionRadius,
              ),
              border: large ? null : Border.all(color: line),
            ),
            child: Icon(icon, size: AppDimensions.rdMedallionIcon, color: ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: large
                        ? AppTypography.titleMedium.copyWith(
                            color: AppColors.bleuProfond,
                            fontWeight: FontWeight.w700,
                          )
                        : AppTypography.titleSmall.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style:
                        (large
                                ? AppTypography.rdCardNote
                                : AppTypography.bodySmall)
                            .copyWith(color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: AppSpacing.md),
            action!,
          ],
        ],
      ),
      if (below != null) ...[
        const SizedBox(height: AppSpacing.md),
        Align(alignment: AlignmentDirectional.centerStart, child: below),
      ],
      SizedBox(height: large ? AppSpacing.lg : AppDimensions.rdTilePad),
      if (!large)
        SizedBox(
          height: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [line, line.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
      if (!large) const SizedBox(height: AppDimensions.rdTilePad),
    ],
  );
}
