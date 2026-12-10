import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_figure_grid.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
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
    final cells = <ResultsFigure>[
      ResultsFigure(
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
      ResultsFigure(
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
      ResultsFigure(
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
      ResultsFigure(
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
    return ResultsFigureGrid(figures: cells);
  }
}
