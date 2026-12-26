import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_cart_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sans panier latéral, le total et « Voir le panier » restent en bas.
class PosBottomBar extends StatelessWidget {
  final PosState state;
  final int arrivals;
  final VoidCallback onOpen;

  const PosBottomBar({
    super.key,
    required this.state,
    required this.arrivals,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cart = state.cart;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            // Le bouton reste au bord, quelle que soit sa largeur.
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: EtPulse(
                  trigger: arrivals,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cart.isEmpty
                            ? l10n.boutiquePosCartEmpty
                            : l10n.boutiquePosArticles(cart.articleCount),
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        PosText.due(state.checkout),
                        style: AppTypography.titleMedium.copyWith(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Flexible(
                flex: 2,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    KubaButton(
                      icon: Icons.shopping_bag_outlined,
                      label: l10n.boutiquePosSeeCart,
                      onPressed: onOpen,
                    ),
                    if (cart.articleCount > 0)
                      PositionedDirectional(
                        top: -AppSpacing.xs,
                        end: -AppSpacing.xs,
                        child: ExcludeSemantics(
                          child: PosCartBadge(
                            count: cart.articleCount,
                            color: AppColors.financeInk,
                            ringed: true,
                          ),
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
