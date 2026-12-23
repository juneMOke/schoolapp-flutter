import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une carte blanche du tableau de bord v2.
class ResultsBoardCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? border;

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
    child: Padding(padding: padding, child: child),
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

  const ResultsBoardHead({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.ink = AppColors.rdMedallionInk,
    this.soft = AppColors.rdMedallion,
    this.line = AppColors.rdMedallionBorder,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Container(
            width: AppDimensions.rdMedallion,
            height: AppDimensions.rdMedallion,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(
                AppDimensions.rdMedallionRadius,
              ),
              border: Border.all(color: line),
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
                    style: AppTypography.titleSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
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
      const SizedBox(height: AppDimensions.rdTilePad),
      SizedBox(
        height: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [line, line.withValues(alpha: 0)]),
          ),
        ),
      ),
      const SizedBox(height: AppDimensions.rdTilePad),
    ],
  );
}
