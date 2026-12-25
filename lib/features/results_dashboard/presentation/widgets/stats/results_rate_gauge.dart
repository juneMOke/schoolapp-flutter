import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le taux de réussite en demi-jauge, avec le repère du seuil et l'écart
/// depuis la période d'avant (R12).
class ResultsRateGauge extends StatelessWidget {
  final double? rate;
  final int seuil;
  final ResultsComparison? comparison;

  const ResultsRateGauge({
    super.key,
    required this.rate,
    required this.seuil,
    this.comparison,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = resultsRateTone(rate, seuil);
    const width = AppDimensions.rdRateWidth;
    const height = (width + AppDimensions.rdRateStroke) / 2;
    final target = ((rate ?? 0) / 100).clamp(0.0, 1.0);
    Widget arc(double f) => CustomPaint(
      size: const Size(width, height),
      painter: ResultsRateGaugePainter(
        fraction: f,
        color: color,
        seuil: seuil / 100,
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                ExcludeSemantics(
                  child: resultsMotion(context)
                      ? TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: target),
                          duration: AppMotion.travel,
                          curve: AppMotion.glide,
                          builder: (context, f, _) => arc(f),
                        )
                      : arc(target),
                ),
                Positioned(
                  bottom: 0,
                  child: Column(
                    children: [
                      ResultsCount(
                        value: rate,
                        format: (v) => '${v.round()}%',
                        style: AppTypography.rdRateFigure.copyWith(
                          color: AppColors.bleuProfond,
                        ),
                      ),
                      Text(
                        l10n.rdRateCaption,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (comparison?.tauxDeltaPts case final delta?) ...[
          const SizedBox(height: AppSpacing.lg),
          ResultsTrendPill(delta: delta, code: comparison!.code),
        ],
      ],
    );
  }
}

/// « stable depuis P3 », « ↗ +2 pts ». Sans [code], l'écart seul.
class ResultsTrendPill extends StatelessWidget {
  final double delta;
  final String? code;

  const ResultsTrendPill({super.key, required this.delta, this.code});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = ResultsFormat.deltaPoints(delta);
    final since = code;
    final (ink, soft) = switch (points) {
      > 0 => (AppColors.rdReadyInk, AppColors.rdReadySoft),
      < 0 => (AppColors.rdLateInk, AppColors.rdLateSoft),
      // Sous un élève, « stable » ne dit ni bien ni mal.
      _ when since == null => (AppColors.textSecondary, AppColors.rdFigure),
      _ => (AppColors.rdReadyInk, AppColors.rdReadySoft),
    };
    final text = since == null
        ? ResultsFormat.delta(l10n, delta)
        : points == 0
        ? l10n.rdStableSince(since)
        : l10n.rdDeltaSince(ResultsFormat.delta(l10n, delta), since);
    return DecoratedBox(
      decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brPill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.rdFriseGap,
          vertical: AppSpacing.xs / 2 + 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (points != 0 || since != null) ...[
              Icon(
                points < 0 ? Icons.trending_down : Icons.trending_up,
                size: AppDimensions.rdStateIcon,
                color: ink,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelMedium.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultsRateGaugePainter extends CustomPainter {
  final double fraction;
  final Color color;
  final double seuil;

  const ResultsRateGaugePainter({
    required this.fraction,
    required this.color,
    required this.seuil,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppDimensions.rdRateStroke;
    final radius = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.width / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);
    Paint pen() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      pen()..color = AppColors.rdNeutralSoft,
    );
    if (fraction > 0) {
      canvas.drawArc(
        rect,
        math.pi,
        math.pi * fraction,
        false,
        pen()
          ..shader = LinearGradient(
            colors: [Color.lerp(color, Colors.white, 0.4)!, color],
          ).createShader(Offset.zero & size),
      );
    }
    // Le seuil, en pointillés à travers l'arc.
    final angle = math.pi * (1 + seuil);
    final direction = Offset(math.cos(angle), math.sin(angle));
    final from = center + direction * (radius + stroke / 2 + 2);
    final tick = Paint()
      ..color = AppColors.bleuProfond
      ..strokeWidth = 1;
    const step = AppDimensions.rdSplitGap * 2;
    for (var d = 0.0; d < AppDimensions.rdRateTick; d += step) {
      canvas.drawLine(
        from - direction * d,
        from - direction * (d + step / 2),
        tick,
      );
    }
  }

  @override
  bool shouldRepaint(ResultsRateGaugePainter old) =>
      old.fraction != fraction || old.color != color || old.seuil != seuil;
}
