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

  const EteeloSectionHead({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.tone = AppColors.bleuArdoise,
    this.soft = AppColors.surfaceAlt,
    this.trailing,
    this.serif = false,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: AppDimensions.filterNavIcon + AppSpacing.xs,
        height: AppDimensions.filterNavIcon + AppSpacing.xs,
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
              style: serif
                  ? AppTypography.titleMedium.copyWith(
                      fontFamily: AppTypography.displayMedium.fontFamily,
                    )
                  : AppTypography.titleSmall,
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: AppTypography.bodySmall.copyWith(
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
