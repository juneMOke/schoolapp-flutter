import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// L'état « appui », obligatoire sur tablette (le survol n'existe pas au
/// doigt) : la carte se resserre à 0,98 (un petit bouton : 0,94) ; le focus
/// clavier dessine un contour or doux de 3 dp ; Entrée et Espace activent.
class EtPressable extends StatefulWidget {
  const EtPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = AppDimensions.motionCardPressScale,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(AppDimensions.motionPressableRadius),
    ),
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final BorderRadius borderRadius;
  final String? semanticLabel;

  @override
  State<EtPressable> createState() => _EtPressableState();
}

class _EtPressableState extends State<EtPressable> {
  bool _down = false;
  bool _focus = false;

  void _press(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final reduce = etReduceMotion(context);
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled ? SystemMouseCursors.click : MouseCursor.defer,
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: enabled ? (_) => _press(true) : null,
          onTapUp: enabled ? (_) => _press(false) : null,
          onTapCancel: enabled ? () => _press(false) : null,
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _down && !reduce ? widget.pressedScale : 1,
            duration: reduce ? Duration.zero : AppMotion.micro,
            curve: AppMotion.easeOut,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: widget.borderRadius,
                border: _focus
                    ? Border.all(
                        color: AppColors.orDoux,
                        width: AppDimensions.motionFocusRing,
                      )
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
