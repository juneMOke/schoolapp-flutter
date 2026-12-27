import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Mène [builder] de 0 à 1 à l'arrivée, au tempo des barres du tableau de
/// bord. Mouvement réduit : posé d'emblée.
class DashFill extends StatelessWidget {
  final Widget Function(double progress) builder;

  const DashFill({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final tempo = DashboardMotion.of(context);
    if (etReduceMotion(context) || !tempo.figuresMove) return builder(1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: tempo.bars,
      curve: AppMotion.glide,
      builder: (context, progress, _) => builder(progress),
    );
  }
}

/// Une barre de [value] % sur sa piste, qui se remplit de gauche à droite.
class DashBar extends StatelessWidget {
  final int value;
  final Color color;

  const DashBar({super.key, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => DashFill(
    builder: (progress) => ClipRRect(
      borderRadius: AppRadius.brPill,
      child: SizedBox(
        height: AppDimensions.hrPresDashCategoryBar,
        child: ColoredBox(
          color: AppColors.surfaceAlt,
          child: FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: (value / 100 * progress).clamp(0.0, 1.0),
            child: ColoredBox(color: color),
          ),
        ),
      ),
    ),
  );
}

/// Les hachures de « non pointé ».
class DashHatchPainter extends CustomPainter {
  const DashHatchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = AppColors.presenceMarkNoneBorder
      ..strokeWidth = AppDimensions.hrPresDashHatchStroke;
    canvas
      ..save()
      ..clipRect(Offset.zero & size)
      ..drawRect(
        Offset.zero & size,
        Paint()..color = AppColors.presenceMarkNoneSoft,
      );
    for (
      var x = -size.height;
      x < size.width;
      x += AppDimensions.hrPresDashHatchStep
    ) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + size.height, 0),
        stroke,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DashHatchPainter oldDelegate) => false;
}

/// Une entrée de légende ; [color] `null` : hachurée. [count] : son effectif.
typedef DashLegendEntry = ({String label, Color? color, int? count});

class DashLegend extends StatelessWidget {
  final List<DashLegendEntry> entries;

  const DashLegend({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelMedium.copyWith(
      color: AppColors.textSecondary,
    );
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        for (final entry in entries)
          MergeSemantics(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                DashSwatch(
                  color: entry.color,
                  width: AppDimensions.hrPresDashLegendDot,
                  height: AppDimensions.hrPresDashLegendDot,
                  radius: AppDimensions.hrPresDashLegendDot / 3,
                ),
                const SizedBox(width: AppSpacing.tight),
                Flexible(child: Text(entry.label, style: style)),
                if (entry.count case final count?) ...[
                  const SizedBox(width: AppSpacing.tight),
                  Text(
                    '$count',
                    style: style.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Un aplat de couleur, ou des hachures quand [color] est `null`.
class DashSwatch extends StatelessWidget {
  final Color? color;
  final double width;
  final double height;
  final double radius;

  const DashSwatch({
    super.key,
    required this.color,
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox(
      width: width,
      height: height,
      child: color == null
          ? const CustomPaint(painter: DashHatchPainter())
          : ColoredBox(color: color!),
    ),
  );
}
