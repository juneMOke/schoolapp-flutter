import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_label.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une barre du graphique, son effectif au-dessus et son nom dessous. Toute
/// la colonne se touche.
class ClassDashChartBar extends StatelessWidget {
  final ClassDashRow row;
  final int index;
  final double plotHeight;
  final double barHeight;
  final bool lit;
  final bool faded;
  final ValueChanged<bool> onLight;
  final VoidCallback onTap;

  const ClassDashChartBar({
    super.key,
    required this.row,
    required this.index,
    required this.plotHeight,
    required this.barHeight,
    required this.lit,
    required this.faded,
    required this.onLight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final load = row.load;
    final style = ClassDashCycleStyle.of(row.family);
    return Semantics(
      button: true,
      label: l10n.clsDashBarLabel(
        row.classroom.name,
        load.total,
        load.girls,
        load.boys,
      ),
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        onHover: onLight,
        onHighlightChanged: onLight,
        hoverColor: Colors.transparent,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          children: [
            SizedBox(
              height: plotHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    formatCount(load.total),
                    style: AppTypography.finance.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.financeInk,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs / 2),
                  AnimatedOpacity(
                    opacity: faded ? AppDimensions.clsDashFade : 1,
                    duration: etDuration(context, AppMotion.fast),
                    child: _bar(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              ClassDashLabel.of(row),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: lit ? style.ink : AppColors.financeInk,
              ),
            ),
            Text(
              l10n.clsDashGirlsPercent(
                ClassDashFigures.percent(load.girls, load.total),
              ),
              maxLines: 1,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.textMutedAa,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// La barre pousse du bas, chacune après sa voisine.
  Widget _bar(BuildContext context) {
    final load = row.load;
    final grow = AppMotion.dashBars + AppMotion.stagger * index;
    final wait = grow.inMilliseconds == 0
        ? 0.0
        : (AppMotion.stagger * index).inMilliseconds / grow.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: etDuration(context, grow),
      curve: Interval(wait, 1, curve: AppMotion.glide),
      builder: (context, value, child) => SizedBox(
        width: classDashNarrow(context)
            ? AppDimensions.clsDashChartBarCompact
            : AppDimensions.clsDashChartBar,
        height: barHeight * value,
        child: child,
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.clsDashChartRadius),
          bottom: Radius.circular(AppSpacing.xs / 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (count, color) in [
              (load.others, AppColors.clsDashOthers),
              (load.girls, AppColors.clsDashGirls),
              (load.boys, AppColors.clsDashBoys),
            ])
              if (count > 0)
                Expanded(
                  flex: count,
                  child: ColoredBox(color: color),
                ),
          ],
        ),
      ),
    );
  }
}
