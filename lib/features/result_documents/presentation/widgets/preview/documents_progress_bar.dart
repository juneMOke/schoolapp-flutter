import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// La barre de génération : ses rayures défilent tant que le serveur
/// travaille ; unie en « réduire les animations ».
class DocumentsProgressBar extends StatefulWidget {
  /// 0 à 1 ; `null` tant que le total est inconnu.
  final double? value;

  const DocumentsProgressBar({super.key, required this.value});

  @override
  State<DocumentsProgressBar> createState() => _DocumentsProgressBarState();
}

class _DocumentsProgressBarState extends State<DocumentsProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _stripes = AnimationController(
    vsync: this,
    duration: AppMotion.docStripe,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!resultsMotion(context)) {
      _stripes.stop();
    } else if (!_stripes.isAnimating) {
      _stripes.repeat();
    }
  }

  @override
  void dispose() {
    _stripes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return ClipRRect(
      borderRadius: AppRadius.brPill,
      child: SizedBox(
        height: AppDimensions.docProgressBar,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.rdNeutralSoft),
            TweenAnimationBuilder<double>(
              tween: Tween(end: (widget.value ?? 0).clamp(0.04, 1)),
              duration: motion ? AppMotion.stepIn : Duration.zero,
              builder: (context, v, child) => FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: v,
                child: child,
              ),
              child: ClipRRect(
                borderRadius: AppRadius.brPill,
                child: ColoredBox(
                  color: AppColors.terreCuite,
                  child: motion
                      ? CustomPaint(painter: _Stripes(_stripes))
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stripes extends CustomPainter {
  final Animation<double> phase;

  _Stripes(this.phase) : super(repaint: phase);

  @override
  void paint(Canvas canvas, Size size) {
    const step = AppDimensions.docProgressStripe;
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.28);
    for (
      var x = -2 * step + phase.value * step;
      x < size.width + step;
      x += step
    ) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + step / 2, size.height)
          ..lineTo(x + step / 2 + size.height, 0)
          ..lineTo(x + size.height, 0)
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Stripes oldDelegate) => oldDelegate.phase != phase;
}
