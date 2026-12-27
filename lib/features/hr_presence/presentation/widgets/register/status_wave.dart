import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_tone.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un statut qui change dans la liste : une vague de sa couleur traverse la
/// ligne, derrière son contenu. Rien à l'ouverture ni à une relecture qui ne
/// change rien.
class StatusWave extends StatefulWidget {
  final PresenceStatus status;
  final Widget child;

  const StatusWave({super.key, required this.status, required this.child});

  @override
  State<StatusWave> createState() => _StatusWaveState();
}

class _StatusWaveState extends State<StatusWave>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run;

  @override
  void initState() {
    super.initState();
    _run = AnimationController(
      vsync: this,
      duration: AppMotion.hrPresRegWave,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(StatusWave old) {
    super.didUpdateWidget(old);
    if (old.status != widget.status && !etReduceMotion(context)) {
      _run.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _WavePainter(_run, PresenceTone.of(widget.status).color),
    child: widget.child,
  );
}

class _WavePainter extends CustomPainter {
  final Animation<double> run;
  final Color color;

  _WavePainter(this.run, this.color) : super(repaint: run);

  @override
  void paint(Canvas canvas, Size size) {
    if (run.value >= 1) return;
    final width = size.width * AppDimensions.hrPresRegWavePart;
    final left =
        -width + (size.width + width) * AppMotion.inOut.transform(run.value);
    final band = Rect.fromLTWH(left, 0, width, size.height);
    final clear = color.withValues(alpha: 0);
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(
        band,
        Paint()
          ..shader = LinearGradient(
            colors: [
              clear,
              color.withValues(alpha: AppDimensions.hrPresRegWaveOpacity),
              clear,
            ],
          ).createShader(band),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}
