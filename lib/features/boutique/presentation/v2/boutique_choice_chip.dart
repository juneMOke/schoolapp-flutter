import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La puce de choix de la Boutique v2 : blanche au repos, pleine une fois
/// choisie, avec une icône et un nombre au besoin (« Uniforme 4 »).
class BoutiqueChoiceChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? iconColor;
  final int? count;
  final bool selected;

  /// Le plein de la puce choisie.
  final Color fill;
  final VoidCallback? onTap;

  const BoutiqueChoiceChip({
    super.key,
    required this.label,
    this.icon,
    this.iconColor,
    this.count,
    required this.selected,
    this.fill = AppColors.bleuArdoise,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.textOnDark : AppColors.financeInk;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: AppColors.surfaceRaised.withValues(alpha: 0),
        child: InkWell(
          borderRadius: AppRadius.brPill,
          onTap: onTap,
          // La cible fait 48 au doigt ; la pastille garde sa hauteur.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(
                context,
                AppDimensions.boutiqueStockChip,
              ),
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: etDuration(context, AppMotion.fast),
                constraints: const BoxConstraints(
                  minHeight: AppDimensions.boutiqueStockChip,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: selected ? fill : AppColors.surfaceRaised,
                  borderRadius: AppRadius.brPill,
                  border: Border.all(color: selected ? fill : AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon case final i?) ...[
                      Icon(
                        i,
                        size: AppDimensions.finFeesEditIcon,
                        color: selected ? ink : iconColor ?? ink,
                      ),
                      const SizedBox(width: AppSpacing.tight),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: AppTypography.finance.copyWith(
                          color: ink,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (count case final n?) ...[
                      const SizedBox(width: AppSpacing.tight),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.tight,
                          vertical: AppDimensions.finFeesPillPadV,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.kubaBannerTileHover
                              : AppColors.finCollectSwitch,
                          borderRadius: AppRadius.brPill,
                        ),
                        child: Text(
                          '$n',
                          style: AppTypography.labelSmall.copyWith(
                            color: ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
