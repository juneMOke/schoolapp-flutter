import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La confirmation d'un geste dans sa popin : voile, tampon, coche (ou
/// croix), tenue [hold], puis fondu de 200 ms et [onDone]. Ensuite : la
/// popin se ferme, la liste se met à jour, la ligne reçoit un `EtFlash`.
///
/// Maquette : `DsbModal.done` — voile 0–200 ms, tampon 0–450 ms
/// (0,4 et −12° → 1,12 et +3° → 1), trait 200–550 ms.
/// En mouvement réduit : tout est posé d'emblée, la tenue reste.
class EtConfirmOverlay extends StatefulWidget {
  const EtConfirmOverlay({
    super.key,
    required this.label,
    this.sub,
    this.tone = EtTone.ok,
    this.cross = false,
    this.hold = AppMotion.confirm,
    this.onDone,
  });

  final String label;
  final String? sub;
  final EtTone tone;

  /// Une croix (annulation) au lieu de la coche.
  final bool cross;
  final Duration hold;
  final VoidCallback? onDone;

  @override
  State<EtConfirmOverlay> createState() => _EtConfirmOverlayState();
}

/// Les repères de la maquette, en millisecondes depuis le début.
const double _veilEnd = 200;
const double _stampEnd = 450;
const double _tickStart = 200;
const double _tickEnd = 550;

class _EtConfirmOverlayState extends State<EtConfirmOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _in = AnimationController(
    vsync: this,
    duration: widget.hold,
  );
  late final AnimationController _out = AnimationController(
    vsync: this,
    duration: AppMotion.confirmFade,
  );

  double get _ms => widget.hold.inMilliseconds.toDouble();

  late final Animation<double> _veil = CurvedAnimation(
    parent: _in,
    curve: Interval(0, _veilEnd / _ms, curve: AppMotion.easeOut),
  );
  late final Animation<double> _stampT = CurvedAnimation(
    parent: _in,
    curve: Interval(0, _stampEnd / _ms),
  );
  late final Animation<double> _tick = CurvedAnimation(
    parent: _in,
    curve: Interval(_tickStart / _ms, _tickEnd / _ms, curve: AppMotion.easeOut),
  );

  static final _stampScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: AppDimensions.motionStampFrom,
        end: AppDimensions.motionStampPeak,
      ).chain(CurveTween(curve: AppMotion.spring)),
      weight: 60,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: AppDimensions.motionStampPeak,
        end: 1.0,
      ).chain(CurveTween(curve: AppMotion.spring)),
      weight: 40,
    ),
  ]);
  static final _stampTurn = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: AppDimensions.motionStampTurnFrom,
        end: AppDimensions.motionStampTurnPeak,
      ),
      weight: 60,
    ),
    TweenSequenceItem(
      tween: Tween(begin: AppDimensions.motionStampTurnPeak, end: 0.0),
      weight: 40,
    ),
  ]);

  Timer? _held;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (etReduceMotion(context)) {
      _in.value = 1;
      _held = Timer(widget.hold, _done);
    } else {
      _in.forward().whenCompleteOrCancel(() {
        if (!mounted || !_in.isCompleted) return;
        _out.forward().whenCompleteOrCancel(() {
          if (mounted && _out.isCompleted) _done();
        });
      });
    }
  }

  /// Une fenêtre déjà refermée reste montée le temps de sa sortie : sans cette
  /// garde, [EtConfirmOverlay.onDone] refermerait la page derrière elle.
  void _done() {
    if (!mounted || ModalRoute.of(context)?.isActive == false) return;
    widget.onDone?.call();
  }

  @override
  void dispose() {
    _held?.cancel();
    _in.dispose();
    _out.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    label: widget.sub == null ? widget.label : '${widget.label}. ${widget.sub}',
    child: ExcludeSemantics(
      child: AnimatedBuilder(
        animation: Listenable.merge([_in, _out]),
        builder: (context, _) {
          final s = _stampScale.transform(_stampT.value);
          final r = _stampTurn.transform(_stampT.value) * math.pi / 180;
          return Opacity(
            opacity: (1 - _out.value) * _veil.value,
            child: Container(
              color: AppColors.motionConfirmVeil,
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.rotate(
                    angle: r,
                    child: Transform.scale(
                      scale: s,
                      child: Container(
                        width: AppDimensions.motionStampSize,
                        height: AppDimensions.motionStampSize,
                        decoration: BoxDecoration(
                          color: widget.tone.strong,
                          shape: BoxShape.circle,
                        ),
                        child: CustomPaint(
                          painter: _MarkPainter(
                            progress: _tick.value,
                            cross: widget.cross,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.motionStampGap),
                  Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: widget.tone.strong,
                    ),
                  ),
                  if (widget.sub case final sub?) ...[
                    const SizedBox(height: AppDimensions.motionStampSubGap),
                    Text(
                      sub,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.gestureNeutral,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    ),
  );
}

/// La coche ou la croix, tracée progressivement ([progress] de 0 à 1).
class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.progress, required this.cross});

  final double progress;
  final bool cross;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textOnDark
      ..strokeWidth = AppDimensions.motionStampStroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final w = size.width, h = size.height;
    final path = Path();
    if (cross) {
      path
        ..moveTo(w * .34, h * .34)
        ..lineTo(w * .66, h * .66)
        ..moveTo(w * .66, h * .34)
        ..lineTo(w * .34, h * .66);
    } else {
      path
        ..moveTo(w * .3, h * .52)
        ..lineTo(w * .44, h * .66)
        ..lineTo(w * .72, h * .38);
    }
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (s, m) => s + m.length);
    var left = total * progress;
    for (final m in metrics) {
      if (left <= 0) break;
      canvas.drawPath(m.extractPath(0, math.min(left, m.length)), paint);
      left -= m.length;
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.progress != progress || old.cross != cross;
}
