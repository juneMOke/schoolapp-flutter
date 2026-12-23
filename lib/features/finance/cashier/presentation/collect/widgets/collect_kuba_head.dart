import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/kuba_pattern_layer.dart';

/// Le fond bleu à motif kuba de l'encaissement : bandeau, tête du
/// récapitulatif et des popins ; un filet or en haut avec [filet].
class CollectKubaHead extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool filet;

  /// Le bandeau d'un geste qui perd quelque chose : il finit en rouge.
  final bool danger;

  const CollectKubaHead({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimensions.finCollectHeadSide,
      vertical: AppDimensions.finCollectGap,
    ),
    this.filet = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          AppColors.kubaBannerStart,
          AppColors.kubaBannerMid,
          danger ? AppColors.finCollectAbandonEnd : AppColors.kubaBannerEnd,
        ],
      ),
    ),
    child: Stack(
      fit: StackFit.passthrough,
      children: [
        const KubaPatternLayer(),
        Padding(padding: padding, child: child),
        if (filet)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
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
    ),
  );
}

/// Le bouton carré × posé sur un fond kuba.
class CollectKubaClose extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;
  final bool bordered;

  const CollectKubaClose({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.bordered = true,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: tooltip,
    icon: const Icon(Icons.close, size: AppDimensions.finCollectSwapIcon),
    color: AppColors.kubaBannerOn,
    disabledColor: AppColors.kubaBannerOnFaint,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(AppDimensions.finCollectClose),
      minimumSize: const Size.square(AppDimensions.finCollectClose),
      padding: EdgeInsets.zero,
      backgroundColor: AppColors.kubaBannerTile,
      hoverColor: AppColors.kubaBannerTileHover,
      side: bordered
          ? const BorderSide(color: AppColors.kubaBannerOnFaint)
          : BorderSide.none,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(AppDimensions.rowEyeSquare / 3),
        ),
      ),
    ),
  );
}
