import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Le tampon du visa. Posé sous les yeux, il tombe, s'écrase et reste de
/// biais ; une journée déjà visée le montre posé d'emblée.
class VisaStamp extends StatefulWidget {
  final bool signed;

  const VisaStamp({super.key, required this.signed});

  @override
  State<VisaStamp> createState() => _VisaStampState();
}

class _VisaStampState extends State<VisaStamp>
    with SingleTickerProviderStateMixin {
  static const _rest = -7 * math.pi / 180;
  static const _fall = -22 * math.pi / 180;

  late final AnimationController _drop;
  late final _scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.9,
        end: 0.92,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 65,
    ),
    TweenSequenceItem(tween: Tween(begin: 0.92, end: 1), weight: 35),
  ]).animate(_drop);
  late final _turn = Tween(
    begin: _fall,
    end: _rest,
  ).chain(CurveTween(curve: Curves.easeOut)).animate(_drop);

  /// Créée d'emblée : une journée jamais visée ne la lirait qu'en partant.
  @override
  void initState() {
    super.initState();
    _drop = AnimationController(
      vsync: this,
      duration: AppMotion.visaStamp,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(VisaStamp old) {
    super.didUpdateWidget(old);
    if (widget.signed &&
        !old.signed &&
        !MediaQuery.disableAnimationsOf(context)) {
      _drop.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signed = widget.signed;
    final stamp = CustomPaint(
      foregroundPainter: signed
          ? null
          : const DashedRRectPainter(
              color: AppColors.textMuted,
              borderRadius: AppRadius.brPill,
            ),
      child: Container(
        width: AppDimensions.crsTileHero,
        height: AppDimensions.crsTileHero,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: signed
              ? Border.all(color: AppColors.vertSavane, width: 2)
              : null,
        ),
        child: Icon(
          Icons.approval_outlined,
          color: signed ? AppColors.vertSavane : AppColors.textSecondary,
        ),
      ),
    );
    return ExcludeSemantics(
      child: signed
          ? AnimatedBuilder(
              animation: _drop,
              child: stamp,
              builder: (context, child) => Transform.rotate(
                angle: _turn.value,
                child: Transform.scale(scale: _scale.value, child: child),
              ),
            )
          : stamp,
    );
  }
}
