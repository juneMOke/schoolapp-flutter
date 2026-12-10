import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une barre d'une répartition : son effectif et sa couleur.
typedef ResultsBar = ({int count, Color color});

/// Une petite répartition : des barres qui poussent depuis le bas, leur
/// effectif dessous. Une barre vide garde un trait, pour que la tranche se
/// lise. Les barres changent de hauteur à chaque note ; [replayKey] les
/// refait pousser depuis zéro (un autre cours).
class ResultsMiniBars extends StatelessWidget {
  final List<ResultsBar> bars;
  final double height;
  final double barWidth;
  final Object? replayKey;

  /// Les effectifs sous les barres.
  final bool showCounts;

  const ResultsMiniBars({
    super.key,
    required this.bars,
    this.height = AppDimensions.rtbMiniBarsHeight,
    this.barWidth = AppDimensions.rtbMiniBarWidth,
    this.replayKey,
    this.showCounts = true,
  });

  @override
  Widget build(BuildContext context) {
    final most = bars.fold<int>(0, (m, b) => b.count > m ? b.count : m);
    final motion = resultsMotion(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (i, bar) in bars.indexed) ...[
          if (i > 0) const SizedBox(width: AppDimensions.rtbMiniBarGap),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: height,
                width: barWidth,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: _Bar(
                    key: ValueKey(replayKey),
                    fraction: most == 0 ? 0 : bar.count / most,
                    color: bar.color,
                    width: barWidth,
                    height: height,
                    motion: motion,
                  ),
                ),
              ),
              if (showCounts)
                Padding(
                  padding: const EdgeInsets.only(
                    top: AppDimensions.spacingXS / 2,
                  ),
                  child: Text(
                    '${bar.count}',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: AppDimensions.rtbMiniBarLabel,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final double fraction;
  final Color color;
  final double width;
  final double height;
  final bool motion;

  const _Bar({
    super.key,
    required this.fraction,
    required this.color,
    required this.width,
    required this.height,
    required this.motion,
  });

  @override
  Widget build(BuildContext context) {
    Widget bar(double f) => Container(
      width: width,
      height: (height * f).clamp(AppDimensions.rtbHistogramMinBar, height),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppDimensions.rtbMiniBarRadius),
        ),
      ),
    );
    if (!motion) return bar(fraction);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: fraction),
      duration: AppMotion.entranceSlow,
      curve: AppMotion.outCurve,
      builder: (context, f, _) => bar(f),
    );
  }
}
