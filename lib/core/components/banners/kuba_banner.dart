import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le bandeau sombre des écrans RH — livre de paie, fiche d'un agent,
/// récapitulatif des présences : le dégradé des registres de présence, le
/// motif kuba, et un liseré terre cuite, or et savane en pied.
class KubaBanner extends StatelessWidget {
  final Widget child;

  /// Le dégradé du fond ; `null` (le défaut) : celui des registres RH. Le
  /// calendrier scolaire y passe sa teinte (liste : finit en brun ; brouillon,
  /// archivé).
  final List<Color>? colors;

  /// Le liseré tricolore en pied ; vrai par défaut.
  final bool stripe;

  /// Un filet or en tête, qui s'efface vers la droite (bandeaux du module
  /// Inscriptions v2) ; faux par défaut.
  final bool goldFilet;

  /// La marge de chaque côté ; 16 par défaut.
  final double side;

  /// La marge du bas ; 16 par défaut, 0 quand des onglets touchent le bord.
  final double bottom;

  const KubaBanner({
    super.key,
    required this.child,
    this.colors,
    this.stripe = true,
    this.goldFilet = false,
    this.side = AppSpacing.lg,
    this.bottom = AppSpacing.lg,
  });

  @override
  Widget build(BuildContext context) {
    final banner = _banner();
    if (!goldFilet) return banner;
    return Stack(
      children: [
        banner,
        Positioned(
          top: 0,
          left: AppRadius.card.x,
          right: AppRadius.card.x,
          height: AppDimensions.insBannerFiletHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.orDoux,
                  AppColors.orDoux.withValues(alpha: 0),
                ],
                stops: const [0, AppDimensions.insSectionFiletFadeStop],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _banner() => ClipRRect(
    borderRadius: AppRadius.brCard,
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              colors ??
              const [
                AppColors.kubaBannerStart,
                AppColors.kubaBannerMid,
                AppColors.kubaBannerEnd,
              ],
        ),
      ),
      // Passthrough : le contenu reçoit toute la largeur du bandeau, et une
      // rangée « de part et d'autre » s'y étale.
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          const KubaPatternLayer(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              side,
              AppSpacing.lg,
              side,
              bottom + (stripe ? AppDimensions.kubaBannerStripe : 0),
            ),
            child: child,
          ),
          if (stripe)
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: AppDimensions.kubaBannerStripe,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.kubaBannerStripeStart,
                      AppColors.kubaBannerStripeMid,
                      AppColors.kubaBannerStripeEnd,
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
