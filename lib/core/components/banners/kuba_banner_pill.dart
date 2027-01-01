import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Une pastille claire du bandeau : « **+13** aujourd'hui », ou la date.
class KubaBannerPill extends StatelessWidget {
  final String text;

  /// La partie en gras, au début du texte (« +13 »).
  final String? strong;
  final IconData? icon;

  const KubaBannerPill({super.key, required this.text, this.strong, this.icon});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.caption.copyWith(color: AppColors.kubaBannerOn);
    final lead = strong;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (lead != null)
                      TextSpan(
                        text: lead,
                        style: style.copyWith(fontWeight: FontWeight.w700),
                      ),
                    TextSpan(
                      text: lead != null && text.startsWith(lead)
                          ? text.substring(lead.length)
                          : text,
                    ),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
