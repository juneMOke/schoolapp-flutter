import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le panier du bandeau, repris en flottant quand le bandeau sort de l'écran :
/// nombre d'articles, montant, lignes dont le prix attend un élève.
class PosCartButton extends StatelessWidget {
  final PosState state;
  final VoidCallback onTap;

  /// Compte les arrivées d'articles : la cible pulse à chacune (M7).
  final int arrivals;

  const PosCartButton({
    super.key,
    required this.state,
    required this.onTap,
    required this.arrivals,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cart = state.cart;
    final count = cart.articleCount;
    final label = cart.isEmpty
        ? l10n.boutiquePosCartEmpty
        : l10n.boutiquePosCartCount(count);
    final due = PosText.due(state.checkout);
    final unpriced = cart.unpricedCount;
    return EtPulse(
      trigger: arrivals,
      child: EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brCard,
        semanticLabel: '${l10n.boutiquePosSeeCart}, $label, $due',
        child: Container(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            // Le voile du bandeau, posé sur son bleu : lisible aussi flottant.
            color: Color.alphaBlend(
              AppColors.kubaBannerTile,
              AppColors.kubaBannerMid,
            ),
            borderRadius: AppRadius.brCard,
            border: Border.all(color: AppColors.calendarBannerTileBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PosCartIcon(count: count, color: AppColors.orDoux),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.kubaBannerOnMuted,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        text: due,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.kubaBannerOn,
                          fontWeight: FontWeight.w700,
                        ),
                        children: [
                          if (unpriced > 0)
                            TextSpan(
                              text: ' ${l10n.boutiquePosUnpriced(unpriced)}',
                              style: AppTextStyles.caption.copyWith(
                                color: AppColors.kubaBannerOnMuted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le sac et sa pastille, qui rebondit quand le nombre change (M5).
class PosCartIcon extends StatelessWidget {
  final int count;
  final Color color;

  const PosCartIcon({super.key, required this.count, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimensions.boutiquePosCartIconBox,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Center(child: Icon(Icons.shopping_bag_outlined, color: color)),
        if (count > 0)
          Positioned(
            top: -AppSpacing.xs,
            right: -AppSpacing.xs,
            child: PosCartBadge(count: count, color: AppColors.terreCuite),
          ),
      ],
    ),
  );
}

/// Le nombre d'articles, sur le sac ou sur « Voir le panier ».
class PosCartBadge extends StatelessWidget {
  final int count;
  final Color color;

  /// Un liseré clair détache la pastille d'un bouton de couleur.
  final bool ringed;

  const PosCartBadge({
    super.key,
    required this.count,
    required this.color,
    this.ringed = false,
  });

  @override
  Widget build(BuildContext context) => EtBump(
    trigger: count,
    child: Container(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.boutiquePosCartBadge,
        minHeight: AppDimensions.boutiquePosCartBadge,
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: color,
        borderRadius: AppRadius.brPill,
        border: ringed ? Border.all(color: AppColors.surfaceRaised) : null,
      ),
      child: Text(
        '$count',
        style: AppTextStyles.badge.copyWith(color: AppColors.textOnDark),
      ),
    ),
  );
}
