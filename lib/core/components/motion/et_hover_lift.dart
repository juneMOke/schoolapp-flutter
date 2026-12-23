import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Une carte qui se soulève au survol (−[lift] dp, ombre), et dit à son
/// contenu qu'elle est survolée : l'œil de la carte se remplit, la bande
/// s'éclaire. Au focus clavier d'un de ses boutons, un contour or doux.
///
/// La souris qui passe sur le bord ne fait pas clignoter la carte : la zone
/// de survol ne bouge pas, seul le dessin monte. Mouvement réduit : l'ombre
/// sans le déplacement, aussitôt.
class EtHoverLift extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered) builder;
  final BorderRadius borderRadius;
  final double lift;

  const EtHoverLift({
    super.key,
    required this.builder,
    required this.borderRadius,
    this.lift = AppDimensions.motionHoverLift,
  });

  @override
  State<EtHoverLift> createState() => _EtHoverLiftState();
}

class _EtHoverLiftState extends State<EtHoverLift> {
  bool _hovered = false;
  bool _focused = false;

  void _onFocus(bool focused) {
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    setState(() => _focused = focused && keyboard);
  }

  @override
  Widget build(BuildContext context) {
    final up = _hovered && !etReduceMotion(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _onFocus,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.medium),
          curve: AppMotion.outCurve,
          transform: Matrix4.translationValues(0, up ? -widget.lift : 0, 0),
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            boxShadow: [
              BoxShadow(
                color: _hovered
                    ? AppColors.motionLiftShadow
                    : AppColors.motionLiftShadowNone,
                blurRadius: AppDimensions.motionLiftBlur,
                offset: const Offset(0, AppDimensions.motionLiftShadowY),
              ),
            ],
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: widget.borderRadius,
            border: _focused
                ? Border.all(
                    color: AppColors.orDoux,
                    width: AppDimensions.motionFocusRing,
                  )
                : null,
          ),
          child: widget.builder(context, _hovered),
        ),
      ),
    );
  }
}
