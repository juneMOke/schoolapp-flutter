import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// M4 (spec v2.1) : quand une valeur calculée change (le barème d'une autre
/// classe), un fond or s'estompe derrière elle en 1,1 s. Rejoué seulement si
/// la valeur change ; rien au premier affichage ni en mouvement réduit.
class AssistantValueFlash extends StatefulWidget {
  final String value;
  final Widget child;

  const AssistantValueFlash({
    super.key,
    required this.value,
    required this.child,
  });

  @override
  State<AssistantValueFlash> createState() => _AssistantValueFlashState();
}

class _AssistantValueFlashState extends State<AssistantValueFlash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: AppMotion.valueFlash,
    value: 1,
  );

  @override
  void didUpdateWidget(covariant AssistantValueFlash old) {
    super.didUpdateWidget(old);
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (old.value != widget.value && !reduce) _flash.forward(from: 0);
  }

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _flash,
    child: widget.child,
    builder: (context, child) {
      final a = AppMotion.gentleOut.transform(1 - _flash.value);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.orDoux.withValues(alpha: 0.35 * a),
          borderRadius: AppRadius.brSm,
        ),
        child: child,
      );
    },
  );
}
