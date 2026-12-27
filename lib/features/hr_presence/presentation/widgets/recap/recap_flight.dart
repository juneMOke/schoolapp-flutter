import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le pointage — un trait en pointillés — la Paie. Une enveloppe file de l'un
/// à l'autre, en boucle, tant que l'envoi est en cours.
class RecapFlight extends StatefulWidget {
  final bool flying;
  final IconData icon;
  final Color tone;

  const RecapFlight({
    super.key,
    required this.flying,
    required this.icon,
    required this.tone,
  });

  @override
  State<RecapFlight> createState() => _RecapFlightState();
}

class _RecapFlightState extends State<RecapFlight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _loop;

  @override
  void initState() {
    super.initState();
    _loop = AnimationController(
      vsync: this,
      duration: AppDimensions.hrPresRecapFlight,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(RecapFlight old) {
    super.didUpdateWidget(old);
    _follow();
  }

  void _follow() {
    final play = widget.flying && !etReduceMotion(context);
    if (play && !_loop.isAnimating) _loop.repeat();
    if (!play) _loop.stop();
  }

  @override
  void dispose() {
    _loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        _tile(Icons.event_available_outlined, AppColors.bleuArdoise),
        SizedBox(
          width: AppDimensions.hrPresRecapFlightWidth,
          height: AppDimensions.hrPresRecapSendTile,
          child: CustomPaint(
            painter: const _Dashes(),
            child: AnimatedBuilder(
              animation: _loop,
              builder: (context, _) => !_loop.isAnimating
                  ? const SizedBox.shrink()
                  : Align(
                      alignment: Alignment(-1 + 2 * _loop.value, 0),
                      child: Opacity(
                        // Elle naît au départ, s'efface à l'arrivée.
                        opacity: math.sin(math.pi * _loop.value),
                        child: const Icon(
                          Icons.mail_outline,
                          size: AppSpacing.xl,
                          color: AppColors.bleuArdoise,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        _tile(widget.icon, widget.tone),
      ],
    ),
  );

  static Widget _tile(IconData icon, Color fill) => Container(
    width: AppDimensions.hrPresRecapSendTile,
    height: AppDimensions.hrPresRecapSendTile,
    decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brMd),
    child: Icon(icon, color: AppColors.textOnDark, size: AppSpacing.sectionGap),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.finCollectCheckBorder
      ..strokeWidth = AppDimensions.hrPresRecapStepLine / 2;
    const dash = AppDimensions.hrPresRecapFlightDash;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash * 2) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}
