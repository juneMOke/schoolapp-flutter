import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Un segment de [HrBar] : un compte, et sa couleur.
class HrBarSegment {
  final int count;
  final Color color;

  /// Hachuré : ce qui reste à faire, plutôt qu'un acquis.
  final bool hatched;

  const HrBarSegment({
    required this.count,
    required this.color,
    this.hatched = false,
  });
}

/// Une barre arrondie sur sa piste : un segment (« Par catégorie ») ou
/// plusieurs bout à bout (« Parité »), chacun valant `count / scale` de la
/// largeur. La piste reste visible : elle donne l'échelle, et c'est elle qu'on
/// lit quand une valeur est nulle.
///
/// Des poids entiers (`flex`) plutôt que des fractions : la somme des parts
/// retombe exactement sur la largeur, sans le pixel de trop qu'un arrondi de
/// flottants ferait déborder.
///
/// Purement décorative : la ligne qui la porte dit ses chiffres en texte.
class HrBar extends StatelessWidget {
  final List<HrBarSegment> segments;

  /// Le compte qui remplit la barre (le total, ou le plus fort).
  final int scale;
  final double height;

  const HrBar({
    super.key,
    required this.segments,
    required this.scale,
    required this.height,
  });

  /// La barre se remplit depuis la gauche, au tempo de la page (M1) ; posée
  /// d'emblée quand le mouvement est réduit.
  Widget _fill(BuildContext context, Widget bar) {
    final tempo = DashboardMotion.of(context);
    if (MediaQuery.disableAnimationsOf(context) || !tempo.figuresMove) {
      return bar;
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: tempo.bars,
      curve: AppMotion.outCurve,
      child: bar,
      builder: (context, t, child) => FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: t,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filled = segments.fold<int>(0, (sum, s) => sum + s.count);
    final rest = scale - filled;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.brPill,
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: AppColors.surfaceAlt,
            // `stretch` : sans hauteur imposée, un `ColoredBox` sans enfant se
            // réduit à 0 dp — seule la piste se voyait.
            child: _fill(
              context,
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final segment in segments)
                    if (segment.count > 0)
                      Expanded(
                        flex: segment.count,
                        child: segment.hatched
                            ? CustomPaint(painter: _Hatch(segment.color))
                            : ColoredBox(color: segment.color),
                      ),
                  if (rest > 0) Spacer(flex: rest),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Des traits à 45° de la couleur du segment, sur son voile.
class _Hatch extends CustomPainter {
  final Color color;

  const _Hatch(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = color.withValues(alpha: AppDimensions.hrHatchVeil),
      );
    final stroke = Paint()
      ..color = color
      ..strokeWidth = AppDimensions.hrHatchStroke;
    for (var x = -size.height; x < size.width; x += AppDimensions.hrHatchStep) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stroke,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hatch old) => old.color != color;
}
