import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une rubrique d'une caisse (R6) : pastille et nom, montant à droite ; la
/// barre de sa part dessous, et « 64 % · 114 reçus · 114 élèves ».
class FinDashShareRow extends StatelessWidget {
  final String label;
  final String value;
  final String caption;
  final double fraction;
  final Color color;
  final VoidCallback? onTap;

  const FinDashShareRow({
    super.key,
    required this.label,
    required this.value,
    required this.caption,
    required this.fraction,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.tight),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppDimensions.finDashDot,
                height: AppDimensions.finDashDot,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppDimensions.finDashShareDotRadius),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                value,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: AppRadius.brPill,
                  child: LinearProgressIndicator(
                    value: fraction.clamp(0, 1),
                    minHeight: AppDimensions.finDashShareBarHeight,
                    color: color,
                    backgroundColor: AppColors.finDashUsdWash,
                    borderRadius: AppRadius.brPill,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                caption,
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return row;
    return Semantics(
      button: true,
      label: '$label, $value, $caption',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.brSm,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: row,
        ),
      ),
    );
  }
}
