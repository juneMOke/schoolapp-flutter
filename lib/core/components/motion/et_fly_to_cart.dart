import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le vol d'une pastille « +[count] » vers le panier, de la couleur de la
/// famille ; à l'arrivée, [onArrive] (un `EtPulse` de la cible).
///
/// Maquette : `bqpFly` — 44 dp, 720 ms, cubic(.45, .05, .35, 1). Images
/// clés : 0 % départ (0,6, transparente) · 15 % monte de 18 dp (1,1,
/// opaque) · 55 % sommet à mi-chemin, 120 dp au-dessus du plus haut des deux
/// points (0,9) · 100 % sur la cible (0,35, opacité 0,5). La cible est le
/// premier panier entièrement visible.
Future<void> etFlyToCart({
  required BuildContext context,
  required Rect from,
  required Rect to,
  required Color color,
  required int count,
  VoidCallback? onArrive,
}) async {
  if (etReduceMotion(context)) {
    onArrive?.call();
    return;
  }
  final overlay = Overlay.of(context);
  final c = AnimationController(vsync: overlay, duration: AppMotion.travel);
  final a = CurvedAnimation(parent: c, curve: AppMotion.travelCurve);
  final path = _FlyPath(from.center, to);
  const half = AppDimensions.motionFlyChip / 2;

  final entry = OverlayEntry(
    builder: (_) => AnimatedBuilder(
      animation: a,
      builder: (_, _) {
        final t = a.value;
        final pos = path.at(t);
        return Positioned(
          left: pos.dx - half,
          top: pos.dy - half,
          child: IgnorePointer(
            child: Opacity(
              opacity: _FlyPath.opacity(t).clamp(0.0, 1.0),
              child: Transform.scale(
                scale: _FlyPath.scale(t),
                child: Container(
                  width: AppDimensions.motionFlyChip,
                  height: AppDimensions.motionFlyChip,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '+$count',
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.textOnDark,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
  overlay.insert(entry);
  try {
    await c.forward().orCancel;
  } on TickerCanceled {
    // La page a fermé pendant le vol : on range quand même.
  } finally {
    entry.remove();
    c.dispose();
  }
  onArrive?.call();
}

/// Le trajet en trois segments de la maquette.
class _FlyPath {
  _FlyPath(this.p0, Rect to)
    : p3 = Offset(to.left + AppDimensions.motionFlyTargetInset, to.center.dy) {
    p1 = p0.translate(0, -AppDimensions.motionFlyLift);
    p2 = Offset(
      (p0.dx + p3.dx) / 2,
      math.min(p0.dy, p3.dy) - AppDimensions.motionFlyArc,
    );
  }

  final Offset p0;
  final Offset p3;
  late final Offset p1;
  late final Offset p2;

  static const _lift = .15;
  static const _top = .55;

  Offset at(double t) {
    if (t < _lift) return Offset.lerp(p0, p1, t / _lift)!;
    if (t < _top) return Offset.lerp(p1, p2, (t - _lift) / (_top - _lift))!;
    return Offset.lerp(p2, p3, (t - _top) / (1 - _top))!;
  }

  static double scale(double t) {
    if (t < _lift) return .6 + (1.1 - .6) * (t / _lift);
    if (t < _top) return 1.1 + (.9 - 1.1) * ((t - _lift) / (_top - _lift));
    return .9 + (.35 - .9) * ((t - _top) / (1 - _top));
  }

  static double opacity(double t) => t < _lift
      ? t / _lift
      : (t < _top ? 1 : 1 - .5 * ((t - _top) / (1 - _top)));
}
