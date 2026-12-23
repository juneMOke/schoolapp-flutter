import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';

/// La courbe des taux, une étiquette par période, la période choisie en or.
class ResultsRateCurve extends StatelessWidget {
  final List<ResultsEvolutionPoint> points;
  final String? selectedKey;

  const ResultsRateCurve({
    super.key,
    required this.points,
    required this.selectedKey,
  });

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context);
    Widget curve(double t) => CustomPaint(
      size: Size.infinite,
      painter: _CurvePainter(
        points: points,
        selected: points.indexWhere((p) => p.cibleKey == selectedKey),
        progress: t,
        scaler: scale,
      ),
    );
    return Semantics(
      label: [
        for (final p in points)
          '${p.code} ${ResultsFormat.whole(p.tauxReussite)} %',
      ].join(', '),
      child: SizedBox(
        height:
            AppDimensions.rdCurveHeight +
            2 * (scale.scale(AppSpacing.lg) - AppSpacing.lg),
        child: resultsMotion(context)
            ? TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: AppMotion.travel,
                curve: AppMotion.glide,
                builder: (context, t, _) => curve(t),
              )
            : curve(1),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final List<ResultsEvolutionPoint> points;
  final int selected;
  final double progress;
  final TextScaler scaler;

  const _CurvePainter({
    required this.points,
    required this.selected,
    required this.progress,
    required this.scaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final band = scaler.scale(AppSpacing.lg) + AppSpacing.sm;
    final top = band;
    final bottom = size.height - band;
    const inset = AppDimensions.rdTabPad;
    final values = [
      for (final p in points)
        if (p.tauxReussite != null) p.tauxReussite!,
    ];
    if (values.isEmpty) return;
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    // Un petit écart ne doit pas passer pour une chute : au moins 20 points
    // d'échelle.
    final span = (high - low) < 20 ? 20.0 : high - low;
    final floor = high - span < low - span / 4 ? low - span / 4 : low - 4;
    double y(double v) {
      final t = ((v - floor) / (high - floor == 0 ? 1 : high - floor)).clamp(
        0.0,
        1.0,
      );
      return bottom - (bottom - top) * t * progress;
    }

    final step = points.length < 2
        ? 0.0
        : (size.width - 2 * inset) / (points.length - 1);
    final spots = [
      for (final (i, p) in points.indexed)
        if (p.tauxReussite case final v?)
          (i, Offset(inset + step * i, y(v)), v),
    ];
    final line = Path()..moveTo(spots.first.$2.dx, spots.first.$2.dy);
    for (final s in spots.skip(1)) {
      line.lineTo(s.$2.dx, s.$2.dy);
    }
    final area = Path.from(line)
      ..lineTo(spots.last.$2.dx, bottom + AppSpacing.xs)
      ..lineTo(spots.first.$2.dx, bottom + AppSpacing.xs)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = AppColors.rdCurveFill)
      ..drawPath(
        line,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppDimensions.rdSplitGap
          ..strokeJoin = StrokeJoin.round
          ..color = AppColors.rdReady,
      );
    for (final (i, spot, v) in spots) {
      final on = i == selected;
      canvas
        ..drawCircle(
          spot,
          AppDimensions.rdCurveDot + 1,
          Paint()..color = on ? AppColors.surfaceRaised : AppColors.rdReady,
        )
        ..drawCircle(
          spot,
          on ? AppDimensions.rdCurveDot : AppDimensions.rdCurveDot - 1.5,
          Paint()..color = on ? AppColors.orDoux : AppColors.surfaceRaised,
        );
      _text(canvas, '${v.round()}', spot.dx, spot.dy - AppSpacing.sm, on, true);
    }
    for (final (i, p) in points.indexed) {
      _text(
        canvas,
        p.code,
        inset + step * i,
        bottom + AppSpacing.sm,
        i == selected,
        false,
      );
    }
  }

  void _text(
    Canvas canvas,
    String text,
    double x,
    double y,
    bool on,
    bool above,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: AppTypography.resultsBannerText.copyWith(
          color: on ? AppColors.bleuProfond : AppColors.textMutedAa,
          fontWeight: on ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    painter
      ..paint(
        canvas,
        Offset(x - painter.width / 2, above ? y - painter.height : y),
      )
      ..dispose();
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.points != points ||
      old.selected != selected ||
      old.progress != progress ||
      old.scaler != scaler;
}
