import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un cadre des popins Dépenses : titre à icône, contenu, et en rouge à
/// bord gauche quand il demande un motif.
class ExpenseSheetCard extends StatelessWidget {
  final IconData? icon;
  final String? title;
  final Widget child;
  final bool alert;

  const ExpenseSheetCard({
    super.key,
    required this.child,
    this.icon,
    this.title,
    this.alert = false,
  });

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final accent = alert ? AppColors.error : AppColors.terreCuite;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: alert
            ? Color.alphaBlend(
                AppColors.error.withValues(alpha: 0.06),
                AppColors.surface,
              )
            : AppColors.surface,
        borderRadius: AppRadius.brCard,
        border: Border.all(
          color: alert
              ? AppColors.error.withValues(alpha: 0.35)
              : AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null) ...[
                  Row(
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: AppDimensions.depRowActionIcon,
                          color: accent,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Expanded(
                        child: Text(
                          title,
                          style: AppTypography.labelLarge.copyWith(
                            color: alert ? accent : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                child,
              ],
            ),
          ),
          if (alert)
            const Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: AppDimensions.depSheetEdge,
              child: ColoredBox(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}
