import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chart_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une barre par classe, filles sur garçons, et le trait de la moyenne. La
/// barre survolée — ou tenue au doigt — dit ses nombres, les autres
/// s'estompent. Trop étroit, le graphique défile de côté.
class ClassDashChart extends StatefulWidget {
  final ClassDashCycle cycle;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashChart({super.key, required this.cycle, required this.onClass});

  @override
  State<ClassDashChart> createState() => _ClassDashChartState();
}

class _ClassDashChartState extends State<ClassDashChart> {
  final _scroll = ScrollController();
  int? _lit;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _light(int index, bool on) {
    if (on) {
      setState(() => _lit = index);
    } else if (_lit == index) {
      setState(() => _lit = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = widget.cycle.rows;
    final scaler = MediaQuery.textScalerOf(context);
    final headroom = scaler.scale(AppDimensions.clsDashChartHeadroom);
    final plot = AppDimensions.clsDashChartMax + headroom;
    final largest = rows.map((r) => r.load.total).fold(1, math.max<int>);
    final average = ClassDashFigures.averageOf(
      widget.cycle.load.total,
      rows.length,
    );
    final averageTop = plot - AppDimensions.clsDashChartMax * average / largest;
    // L'étiquette de la moyenne se pose sur son trait, au bord droit ; si le
    // nombre de la dernière barre est là, elle passe au-dessus de lui.
    final tagHeight = scaler.scale(AppSpacing.sectionGap);
    final lastTop =
        plot -
        AppDimensions.clsDashChartMax *
            (rows.lastOrNull?.load.total ?? 0) /
            largest -
        scaler.scale(AppSpacing.xl);
    final tagTop = math.max<double>(
      0,
      (lastTop < averageTop ? math.min(averageTop, lastTop) : averageTop) -
          tagHeight,
    );
    final slotMin = scaler.scale(AppDimensions.clsDashChartSlotMin);
    return LayoutBuilder(
      builder: (context, box) {
        final width = math.max(box.maxWidth, slotMin * rows.length);
        final slot = width / rows.length;
        final lit = _lit;
        return Stack(
          children: [
            SingleChildScrollView(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: width,
                child: Stack(
                  children: [
                    Positioned(
                      top: averageTop,
                      left: 0,
                      right: 0,
                      child: const _DashedLine(),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final (i, row) in rows.indexed)
                          Expanded(
                            child: ClassDashChartBar(
                              row: row,
                              index: i,
                              plotHeight: plot,
                              barHeight:
                                  AppDimensions.clsDashChartMax *
                                  row.load.total /
                                  largest,
                              lit: lit == i,
                              faded: lit != null && lit != i,
                              onLight: (on) => _light(i, on),
                              onTap: () => widget.onClass(row),
                            ),
                          ),
                      ],
                    ),
                    if (lit != null && lit < rows.length)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomSingleChildLayout(
                            delegate: _BubbleAt(
                              center: slot * (lit + 0.5),
                              barTop:
                                  plot -
                                  AppDimensions.clsDashChartMax *
                                      rows[lit].load.total /
                                      largest -
                                  scaler.scale(AppSpacing.xl),
                            ),
                            child: _Bubble(row: rows[lit]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            // Hors du défilement : la moyenne reste lisible au téléphone, en
            // haut pour ne couvrir le nombre d'aucune barre.
            Positioned(
              right: 0,
              top: width > box.maxWidth ? 0 : tagTop,
              child: IgnorePointer(
                child: _AverageTag(
                  l10n.clsDashAverage(ClassDashTexts.average(average, l10n)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Pose la bulle au-dessus de sa barre, sans sortir du graphique.
class _BubbleAt extends SingleChildLayoutDelegate {
  final double center;
  final double barTop;

  const _BubbleAt({required this.center, required this.barTop});

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    (center - child.width / 2).clamp(0, math.max(0, size.width - child.width)),
    math.max(0, barTop - child.height),
  );

  @override
  bool shouldRelayout(_BubbleAt old) =>
      old.center != center || old.barTop != barTop;
}

class _Bubble extends StatelessWidget {
  final ClassDashRow row;

  const _Bubble({required this.row});

  @override
  Widget build(BuildContext context) {
    final load = row.load;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.financeInk,
        borderRadius: AppRadius.brSm,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.tight,
        ),
        child: Text(
          AppLocalizations.of(context)!.clsDashBubble(
            load.girls,
            load.boys,
            ClassDashFigures.percent(load.girls, load.total),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textOnDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _AverageTag extends StatelessWidget {
  final String text;

  const _AverageTag(this.text);

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Text(
        text,
        style: AppTypography.labelSmall.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) => const CustomPaint(
    size: Size(double.infinity, 1),
    painter: _DashPainter(),
  );
}

class _DashPainter extends CustomPainter {
  const _DashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.clsDashOthers
      ..strokeWidth = 1.5;
    const step = 2 * AppDimensions.clsDashDash;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(math.min(x + AppDimensions.clsDashDash, size.width), 0),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}
