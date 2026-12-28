import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La tête d’un panneau (Première inscription img18, Encaissement) : une pastille teintée et son glyphe,
/// un titre, une phrase dessous, et à droite ce que le bloc y pose.
class EteeloSectionHead extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final Color soft;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  /// Le titre en Lora (la recherche, img18) plutôt qu'en Inter.
  final bool serif;

  /// Les tailles de la maquette Finances v2 (pastille 32, titre 13, phrase
  /// 11). Faux par défaut.
  final bool compact;

  /// Mesures propres à une maquette : côté de la pastille, corps du titre et
  /// de la phrase. Nulles : celles de [compact].
  final double? badgeSize;
  final double? titleSize;
  final double? subtitleSize;

  const EteeloSectionHead({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tone = AppColors.bleuArdoise,
    this.soft = AppColors.surfaceAlt,
    this.trailing,
    this.serif = false,
    this.compact = false,
    this.badgeSize,
    this.titleSize,
    this.subtitleSize,
  });

  double get _badge =>
      badgeSize ?? AppDimensions.filterNavIcon + (compact ? 0 : AppSpacing.xs);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: _badge,
        height: _badge,
        decoration: BoxDecoration(
          color: soft,
          borderRadius: BorderRadius.circular(AppDimensions.filterNavRowRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, color: tone, size: AppDimensions.filterNavGlyph + 2),
      ),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style:
                  (serif
                          ? AppTypography.titleMedium.copyWith(
                              fontFamily:
                                  AppTypography.displayMedium.fontFamily,
                            )
                          : compact
                          ? AppTypography.finance.copyWith(
                              fontWeight: FontWeight.w600,
                            )
                          : AppTypography.titleSmall)
                      .copyWith(fontSize: titleSize),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style:
                    (compact
                            ? AppTypography.labelSmall
                            : AppTypography.bodySmall)
                        .copyWith(
                          fontSize: subtitleSize,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondary,
                        ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
      ?trailing,
    ],
  );
}
