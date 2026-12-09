import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum ResultsDetailMetric { average, passRate }

enum ResultsDetailSort { natural, best }

/// « Par niveau / par classe / par cours » (spec §4.4) : une barre par
/// ligne, regroupées par cycle, avec le repère du seuil. Toucher un niveau ou
/// une classe y descend d'un cran ; un cours ne mène nulle part.
class ResultsDetailSection extends StatefulWidget {
  final ResultsDetail detail;
  final int seuil;
  final ValueChanged<ResultsDetailLine>? onDrill;

  const ResultsDetailSection({
    super.key,
    required this.detail,
    required this.seuil,
    this.onDrill,
  });

  @override
  State<ResultsDetailSection> createState() => _ResultsDetailSectionState();
}

class _ResultsDetailSectionState extends State<ResultsDetailSection> {
  ResultsDetailMetric _metric = ResultsDetailMetric.average;
  ResultsDetailSort _sort = ResultsDetailSort.natural;

  double? _value(ResultsDetailLine line) =>
      _metric == ResultsDetailMetric.average ? line.moyenne : line.tauxReussite;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final drill = widget.detail.kind.drillScope != null ? widget.onDrill : null;
    final groups = widget.detail.groupes;
    // « Du meilleur » range toutes les lignes ensemble : les cycles ne
    // découpent plus la liste.
    final sections = _sort == ResultsDetailSort.natural
        ? [for (final g in groups) (g.cycleLibelle, g.lignes)]
        : [
            (
              null,
              [for (final g in groups) ...g.lignes]
                ..sort((a, b) => (_value(b) ?? -1).compareTo(_value(a) ?? -1)),
            ),
          ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppDimensions.spacingS,
          runSpacing: AppDimensions.spacingS,
          children: [
            ResultsSegmented<ResultsDetailMetric>(
              value: _metric,
              options: [
                (ResultsDetailMetric.average, l10n.rtbMetricAverage),
                (ResultsDetailMetric.passRate, l10n.rtbMetricPassRate),
              ],
              onChanged: (v) => setState(() => _metric = v),
            ),
            ResultsSegmented<ResultsDetailSort>(
              value: _sort,
              options: [
                (ResultsDetailSort.natural, l10n.rtbSortNatural),
                (ResultsDetailSort.best, l10n.rtbSortBest),
              ],
              onChanged: (v) => setState(() => _sort = v),
            ),
          ],
        ),
        for (final (title, lines) in sections) ...[
          if (title != null && title.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(
                top: AppDimensions.spacingM,
                bottom: AppDimensions.spacingXS,
              ),
              child: Text(
                title,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.vertSavane,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else
            const SizedBox(height: AppDimensions.spacingS),
          for (final line in lines)
            _Row(
              line: line,
              value: _value(line),
              seuil: widget.seuil,
              course: widget.detail.kind == ResultsDetailKind.course,
              onTap: drill == null ? null : () => drill(line),
            ),
        ],
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final ResultsDetailLine line;
  final double? value;
  final int seuil;
  final bool course;
  final VoidCallback? onTap;

  const _Row({
    required this.line,
    required this.value,
    required this.seuil,
    required this.course,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = ResultsFormat.tone(value, seuil);
    final sub = course
        ? (line.tauxReussite == null
              ? null
              : l10n.rtbDetailPassRate(ResultsFormat.whole(line.tauxReussite)))
        : l10n.rtbDetailRankedRate(
            line.elevesClasses,
            ResultsFormat.whole(line.tauxReussite),
          );
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.minTouchTarget,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.spacingS - AppDimensions.spacingXS / 2,
            horizontal: AppDimensions.spacingXS,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            line.libelle,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.bodyStrong.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (line.meilleure) ...[
                          const SizedBox(width: AppDimensions.spacingXS),
                          Tooltip(
                            message: l10n.rtbDetailBest,
                            child: const Icon(
                              Icons.circle,
                              size: AppDimensions.rtbBestDot,
                              color: AppColors.rtbGold,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (sub != null)
                      Text(
                        sub,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                    const SizedBox(height: AppDimensions.spacingXS),
                    _ThresholdGauge(value: value, seuil: seuil, color: color),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingM),
              Text(
                value == null ? '—' : '${ResultsFormat.whole(value)} %',
                style: AppTextStyles.bodyStrong.copyWith(
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Une jauge avec le repère du seuil (un trait vertical rouge).
class _ThresholdGauge extends StatelessWidget {
  final double? value;
  final int seuil;
  final Color color;

  const _ThresholdGauge({
    required this.value,
    required this.seuil,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.rtbRankBar,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          ResultsGauge(
            percent: value,
            color: color,
            height: AppDimensions.rtbRankBar,
          ),
          // Le repère du seuil, placé en fraction de la largeur : pas de
          // LayoutBuilder (le panneau peut être mesuré par IntrinsicHeight).
          Align(
            alignment: Alignment(2 * seuil / 100 - 1, 0),
            child: const SizedBox(
              width: AppDimensions.rtbRankMarker,
              height: AppDimensions.rtbRankBar,
              child: ColoredBox(color: AppColors.rtbDownInk),
            ),
          ),
        ],
      ),
    );
  }
}
