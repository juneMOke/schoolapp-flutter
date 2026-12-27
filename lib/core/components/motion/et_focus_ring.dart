import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Le contour or doux d'un élément qui a le focus du clavier, posé autour de
/// son `InkWell` (à qui l'on retire alors son voile de focus). Rien au doigt
/// ni à la souris.
class EtFocusRing extends StatefulWidget {
  final BorderRadius borderRadius;
  final Widget child;

  const EtFocusRing({
    super.key,
    required this.borderRadius,
    required this.child,
  });

  @override
  State<EtFocusRing> createState() => _EtFocusRingState();
}

class _EtFocusRingState extends State<EtFocusRing> {
  bool _focused = false;

  void _onFocus(bool focused) {
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    setState(() => _focused = focused && keyboard);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _onFocus,
    child: DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        border: _focused
            ? Border.all(
                color: AppColors.orDoux,
                width: AppDimensions.motionFocusRing,
              )
            : null,
      ),
      child: widget.child,
    ),
  );
}
