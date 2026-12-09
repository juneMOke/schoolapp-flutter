import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_segmented.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/sections/results_detail_row.dart';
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
    return LayoutBuilder(
      builder: (context, constraints) => _build(
        l10n,
        sections,
        drill,
        inline: constraints.maxWidth >= AppDimensions.rtbDetailInlineMin,
      ),
    );
  }

  Widget _build(
    AppLocalizations l10n,
    List<(String?, List<ResultsDetailLine>)> sections,
    ValueChanged<ResultsDetailLine>? drill, {
    required bool inline,
  }) {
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
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            const SizedBox(height: AppDimensions.spacingS),
          for (final line in lines)
            ResultsDetailRow(
              line: line,
              value: _value(line),
              seuil: widget.seuil,
              course: widget.detail.kind == ResultsDetailKind.course,
              inline: inline,
              onTap: drill == null ? null : () => drill(line),
            ),
        ],
      ],
    );
  }
}
