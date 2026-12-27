import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/chart_entrance.dart';
import 'package:school_app_flutter/core/components/charts/chart_label_density.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_dash_labels.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_chart_data.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les deux courbes de la tendance et la moyenne de présence en pointillés.
/// Une semaine sans pointage laisse un trou : la relier inventerait un taux.
class TrendChart extends StatelessWidget {
  /// Le bas de l'axe tant qu'aucun taux ne passe dessous.
  static const int defaultFloor = 70;
  static const int _step = 10;

  final List<HrAttendanceWeek> weeks;

  const TrendChart({super.key, required this.weeks});

  /// La moyenne des semaines, pesée par leurs jours-agent pointés.
  static int? average(List<HrAttendanceWeek> weeks) {
    var scored = 0;
    var sum = 0;
    for (final week in weeks) {
      final rate = week.presenceRatePct;
      if (rate == null) continue;
      scored += week.scored;
      sum += week.scored * rate;
    }
    return scored == 0 ? null : (sum / scored).round();
  }

  static int floorOf(List<HrAttendanceWeek> weeks) => weeks
      .expand((week) => [week.presenceRatePct, week.punctualityPct])
      .nonNulls
      .fold(
        defaultFloor,
        (floor, rate) => math.min(floor, rate ~/ _step * _step),
      );

  /// « 18/5 ».
  static String weekLabel(HrAttendanceWeek week) {
    final date = DateTime.tryParse(week.weekStart);
    return date == null ? week.weekStart : '${date.day}/${date.month}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dates = MaterialLocalizations.of(context);
    final sentences = [
      for (final week in weeks)
        l10n.hrPresDashTrendPoint(
          HrPresenceDashLabels.mediumDay(week.weekStart, dates),
          HrPresenceDashLabels.percent(week.presenceRatePct, l10n),
          HrPresenceDashLabels.percent(week.punctualityPct, l10n),
        ),
    ];
    final scaler = MediaQuery.textScalerOf(context);
    final axis = scaler.scale(AppDimensions.hrPresDashTrendAxis);
    return Semantics(
      label: sentences.join('\n'),
      excludeSemantics: true,
      child: SizedBox(
        height: AppDimensions.hrPresDashTrendHeight,
        child: LayoutBuilder(
          builder: (context, box) => ChartEntrance(
            builder: (context, motion) => ClipRect(
              clipper: _Reveal(motion.progress),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: _Dots(
                  count: weeks.length,
                  traced: motion.progress >= 1,
                  builder: (context, dots) => LineChart(
                    TrendChartData(
                      weeks: weeks,
                      floor: floorOf(weeks).toDouble(),
                      mean: average(weeks),
                      sentences: sentences,
                      l10n: l10n,
                      axis: axis,
                      axisHeight: scaler.scale(
                        AppDimensions.hrPresDashTrendAxisHeight,
                      ),
                      step: chartLabelStep(
                        count: weeks.length,
                        width: box.maxWidth - axis,
                        minSpacing: AppDimensions.chartAxisLabelMinSpacing,
                      ),
                      dotScale: dots.scaleOf,
                    ).build(),
                    // fl_chart n'interpole qu'une fois les points posés :
                    // avant, il courrait derrière leur éclosion.
                    duration: dots.settled ? motion.duration : Duration.zero,
                    curve: motion.curve,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Les points éclosent l'un après l'autre, une fois la courbe tracée ; posés
/// d'emblée quand la courbe l'est.
class _Dots extends StatefulWidget {
  final int count;
  final bool traced;
  final Widget Function(BuildContext context, _DotsClock dots) builder;

  const _Dots({
    required this.count,
    required this.traced,
    required this.builder,
  });

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> {
  /// La courbe était là au premier affichage : ses points aussi.
  late final bool _still = widget.traced;

  @override
  Widget build(BuildContext context) {
    final total =
        AppMotion.hrPresDashDot +
        AppMotion.hrPresDashDotStep * math.max(0, widget.count - 1);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: _still ? 1 : 0, end: widget.traced ? 1 : 0),
      duration: _still ? Duration.zero : total,
      builder: (context, time, _) =>
          widget.builder(context, _DotsClock(total * time, total)),
    );
  }
}

class _DotsClock {
  final Duration elapsed;
  final Duration total;

  const _DotsClock(this.elapsed, this.total);

  bool get settled => elapsed >= total;

  /// L'échelle du point de rang [index].
  double scaleOf(int index) {
    if (settled) return 1;
    final own = elapsed - AppMotion.hrPresDashDotStep * index;
    return AppMotion.outCurve.transform(
      (own.inMicroseconds / AppMotion.hrPresDashDot.inMicroseconds).clamp(0, 1),
    );
  }
}

/// Dévoile le tracé de gauche à droite. Les points des bords dépassent un
/// peu du cadre : le voile ne les coupe pas.
class _Reveal extends CustomClipper<Rect> {
  final double progress;

  const _Reveal(this.progress);

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    -AppSpacing.lg,
    -AppSpacing.lg,
    size.width * progress + AppSpacing.lg * progress,
    size.height + AppSpacing.lg,
  );

  @override
  bool shouldReclip(_Reveal old) => old.progress != progress;
}
