import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_hover.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres clés (spec §4.2) : moyenne, taux de réussite, élèves
/// classés, notes saisies. Une jauge sous chaque valeur ; l'écart à la
/// période comparée en pastille.
class ResultsKeyFiguresBand extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsKeyFiguresBand({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final figures = dashboard.chiffresCles;
    final header = dashboard.entete;
    final seuil = header.seuil;
    final comparison = figures.comparaison;
    final saisie = figures.saisie;
    final saisieCode = saisie.cibleKey == null
        ? null
        : dashboard.caseOf(saisie.cibleKey!)?.code;
    final unranked = figures.effectif - figures.elevesClasses;
    final cells = <_Figure>[
      _Figure(
        label: l10n.rtbFigureAverage,
        value: figures.moyenne,
        unit: '%',
        color: ResultsFormat.tone(figures.moyenne, seuil),
        gauge: figures.moyenne,
        chip: comparison?.moyenneDeltaPts == null
            ? null
            : ResultsDeltaChip(
                delta: comparison!.moyenneDeltaPts!,
                versus: comparison.code,
              ),
        note: comparison == null ? header.cibleLibelle : null,
      ),
      _Figure(
        label: l10n.rtbFigurePassRate,
        value: figures.tauxReussite,
        unit: '%',
        color: AppColors.rtbUpInk,
        gaugeColor: AppColors.vertSavane,
        gauge: figures.tauxReussite,
        chip: comparison?.tauxDeltaPts == null
            ? null
            : ResultsDeltaChip(
                delta: comparison!.tauxDeltaPts!,
                versus: comparison.code,
              ),
        note: l10n.rtbFigurePassRateNote(seuil),
      ),
      _Figure(
        label: l10n.rtbFigureRanked,
        value: figures.elevesClasses.toDouble(),
        unit: l10n.rtbFigureOutOf(figures.effectif),
        color: AppColors.bleuProfond,
        gaugeColor: AppColors.bleuArdoise,
        gauge: figures.effectif == 0
            ? 0
            : 100 * figures.elevesClasses / figures.effectif,
        note: unranked > 0
            ? l10n.rtbFigureUnranked(unranked)
            : l10n.rtbFigureAllRanked,
      ),
      _Figure(
        label: saisieCode == null
            ? l10n.rtbFigureEntry
            : l10n.rtbFigureEntryIn(saisieCode),
        value: saisie.anneeCloturee ? 100 : saisie.percent,
        unit: '%',
        color: AppColors.rtbGoldInk,
        gaugeColor: AppColors.warning,
        gauge: saisie.anneeCloturee ? 100 : saisie.percent,
        note: saisie.anneeCloturee
            ? l10n.rtbFigureYearClosed
            : saisie.classesEnRetard > 0
            ? l10n.rtbFigureLateClasses(saisie.classesEnRetard)
            : l10n.rtbFigureAllClasses,
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin;
        final compact = constraints.maxWidth < AppBreakpoints.detailCompactMax;
        final perRow = wide ? 4 : 2;
        final rows = <List<_Figure>>[
          for (var i = 0; i < cells.length; i += perRow)
            cells.sublist(i, (i + perRow).clamp(0, cells.length)),
        ];
        return Container(
          decoration: ResultsPanel.decoration(),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (r, row) in rows.indexed) ...[
                if (r > 0) const Divider(height: AppDimensions.rtbDivider),
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, cell) in row.indexed) ...[
                        if (i > 0)
                          const VerticalDivider(
                            width: AppDimensions.rtbDivider,
                          ),
                        Expanded(child: _FigureCell(cell, compact: compact)),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Figure {
  final String label;
  final double? value;
  final String unit;
  final Color color;
  final Color? gaugeColor;
  final double? gauge;
  final Widget? chip;
  final String? note;

  const _Figure({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    this.gaugeColor,
    this.gauge,
    this.chip,
    this.note,
  });
}

class _FigureCell extends StatelessWidget {
  final _Figure figure;
  final bool compact;

  const _FigureCell(this.figure, {required this.compact});

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.pageTitle.copyWith(
      fontSize: compact
          ? AppDimensions.rtbKeyFigureValueCompact
          : AppDimensions.rtbKeyFigureValue,
      fontWeight: FontWeight.w700,
      color: figure.value == null ? AppColors.textMuted : figure.color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ResultsHover(
      builder: (context, hovered) => Semantics(
        container: true,
        child: AnimatedContainer(
          duration: resultsMotion(context) ? AppMotion.fast : Duration.zero,
          color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
          padding: EdgeInsets.all(
            compact
                ? AppDimensions.spacingM - AppDimensions.spacingXS
                : AppDimensions.spacingM + AppDimensions.spacingXS,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                figure.label,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimensions.spacingXS),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: AppDimensions.spacingXS,
                children: [
                  ResultsCount(
                    value: figure.value,
                    format: (v) => ResultsFormat.whole(v),
                    style: valueStyle,
                  ),
                  if (figure.value != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimensions.spacingXS,
                      ),
                      child: Text(
                        figure.unit,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingS),
              ResultsGauge(
                percent: figure.gauge,
                color: figure.gaugeColor ?? figure.color,
                height: AppDimensions.rtbKeyFigureBar,
              ),
              if (figure.chip != null) ...[
                const SizedBox(height: AppDimensions.spacingS),
                figure.chip!,
              ],
              if (figure.note != null) ...[
                const SizedBox(height: AppDimensions.spacingS),
                Text(
                  figure.note!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
