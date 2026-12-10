import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La répartition des élèves classés par tranche de moyenne (spec §4.5) :
/// rouge sous le seuil, bleu jusqu'à 70, vert au-delà. Toucher une barre
/// ouvre la liste de ses élèves.
class ResultsHistogram extends StatelessWidget {
  final List<ResultsBucket> buckets;
  final int seuil;
  final ValueChanged<ResultsBucket> onPick;

  /// « seuil 50 % » : un trait pointillé entre la dernière tranche sous le
  /// seuil et la première au-dessus (Résultats par classe). Sans libellé,
  /// pas de trait (tableau de bord).
  final String? thresholdLabel;

  const ResultsHistogram({
    super.key,
    required this.buckets,
    required this.seuil,
    required this.onPick,
    this.thresholdLabel,
  });

  static const _good = 70;

  Color _colorOf(ResultsBucket b) {
    if (b.below(seuil)) return AppColors.rtbFail;
    if (b.min >= _good) return AppColors.rtbGood;
    return AppColors.rtbMid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final most = buckets.fold<int>(0, (m, b) => b.eleves > m ? b.eleves : m);
    final near = buckets.where((b) => b.procheReussite).toList();
    final motion = resultsMotion(context);
    final split = buckets.indexWhere((b) => !b.below(seuil));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height:
              AppDimensions.rtbHistogramHeight + AppDimensions.rtbChartAxis * 2,
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final b in buckets)
                      Expanded(
                        child: Semantics(
                          button: b.eleves > 0,
                          label: l10n.rtbHistogramBar(b.tranche, b.eleves),
                          child: InkWell(
                            onTap: b.eleves > 0 ? () => onPick(b) : null,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.rtbHistogramBarRadius,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.spacingXS / 2,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    '${b.eleves}',
                                    style: AppTextStyles.caption.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: AppDimensions.spacingXS,
                                  ),
                                  ResultsHover(
                                    builder: (context, hovered) =>
                                        TweenAnimationBuilder<double>(
                                          tween: Tween(
                                            begin: motion ? 0 : 1,
                                            end: 1,
                                          ),
                                          duration: motion
                                              ? AppMotion.entranceSlow
                                              : Duration.zero,
                                          curve: AppMotion.outCurve,
                                          builder: (context, f, _) => Container(
                                            height: most == 0
                                                ? AppDimensions
                                                      .rtbHistogramMinBar
                                                : (AppDimensions
                                                              .rtbHistogramHeight *
                                                          b.eleves /
                                                          most *
                                                          f)
                                                      .clamp(
                                                        AppDimensions
                                                            .rtbHistogramMinBar,
                                                        AppDimensions
                                                            .rtbHistogramHeight,
                                                      ),
                                            decoration: BoxDecoration(
                                              // La barre survolée s'éclaircit.
                                              color: hovered && b.eleves > 0
                                                  ? _colorOf(
                                                      b,
                                                    ).withValues(alpha: 0.7)
                                                  : _colorOf(b),
                                              borderRadius:
                                                  const BorderRadius.vertical(
                                                    top: Radius.circular(
                                                      AppDimensions
                                                          .rtbHistogramBarRadius,
                                                    ),
                                                  ),
                                            ),
                                          ),
                                        ),
                                  ),
                                  const SizedBox(
                                    height: AppDimensions.spacingXS,
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      b.tranche,
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${ResultsFormat.whole(b.part)} %',
                                      style: AppTextStyles.caption.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (thresholdLabel != null && split > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final x = box.maxWidth * split / buckets.length;
                        return Stack(
                          children: [
                            Positioned(
                              left: x,
                              top: AppDimensions.spacingM,
                              bottom: AppDimensions.rtbChartAxis * 2,
                              width: AppDimensions.rclProgressLine / 2,
                              child: const CustomPaint(
                                painter: DashedRRectPainter(
                                  color: AppColors.rtbFail,
                                  borderRadius: BorderRadius.zero,
                                ),
                              ),
                            ),
                            // Au-delà de la moitié, le libellé passe à
                            // gauche du trait : il n'est jamais coupé.
                            Positioned(
                              left: x * 2 <= box.maxWidth
                                  ? x + AppDimensions.spacingXS
                                  : null,
                              right: x * 2 > box.maxWidth
                                  ? box.maxWidth - x + AppDimensions.spacingXS
                                  : null,
                              top: 0,
                              child: Text(
                                thresholdLabel!,
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.rtbDownInk,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
        for (final b in near)
          Padding(
            padding: const EdgeInsets.only(
              top: AppDimensions.spacingM - AppDimensions.spacingXS,
            ),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.rtbNearPassCount(b.eleves),
                    style: const TextStyle(
                      color: AppColors.rtbDownInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: l10n.rtbNearPassText(
                      ResultsFormat.whole(b.min),
                      b.max.floor().toString(),
                    ),
                  ),
                ],
              ),
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}
