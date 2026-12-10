import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_figure_grid.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La synthèse (C14) : moyenne (écart à l'étape précédente), taux de
/// réussite, élèves classés, place dans le niveau (écart au niveau).
class ClassResultsFigures extends StatelessWidget {
  final ClassResultsHeader header;

  const ClassResultsFigures({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seuil = header.seuil;
    final comparison = header.comparaison;
    final level = header.placeNiveau;
    // Seule classe du niveau : « 1ᵉ / 1 classe » (C13), si elle est classée.
    final alone = level == null && header.elevesClasses > 0;
    final levelGap = level?.moyenneNiveau == null || header.moyenne == null
        ? null
        : header.moyenne! - level!.moyenneNiveau!;
    return ResultsFigureGrid(
      figures: [
        ResultsFigure(
          label: l10n.rclFigureAverage,
          value: header.moyenne,
          unit: '%',
          color: ResultsFormat.tone(header.moyenne, seuil),
          gauge: header.moyenne,
          showGauge: false,
          inlineNote: true,
          chip: comparison?.moyenneDeltaPts == null
              ? null
              : ResultsDeltaChip(
                  delta: comparison!.moyenneDeltaPts!,
                  versus: comparison.code,
                ),
          note: header.provisoire
              ? l10n.rclAverageProvisional
              : l10n.rclAverageFinal,
        ),
        ResultsFigure(
          label: l10n.rclFigurePassRate,
          value: header.tauxReussite,
          unit: '%',
          color: AppColors.rtbUpInk,
          gaugeColor: AppColors.vertSavane,
          gauge: header.tauxReussite,
          note: l10n.rclFigurePassSplit(header.reussites, header.echecs),
        ),
        ResultsFigure(
          label: l10n.rclFigureRanked,
          value: header.elevesClasses.toDouble(),
          unit: l10n.rclFigureOutOf(header.effectif),
          color: AppColors.bleuProfond,
          gaugeColor: AppColors.bleuArdoise,
          gauge: header.effectif == 0
              ? 0
              : 100 * header.elevesClasses / header.effectif,
          showGauge: false,
          note: header.nonClasses > 0
              ? l10n.rclFigureUnranked(header.nonClasses)
              : l10n.rclFigureAllRanked,
        ),
        ResultsFigure(
          label: l10n.rclFigureLevelPlace,
          value: level?.place.toDouble() ?? (alone ? 1 : null),
          unit: l10n.rclFigureLevelOutOf(level?.classes ?? 1),
          color: AppColors.bleuProfond,
          showGauge: false,
          inlineNote: true,
          chip: levelGap == null ? null : _LevelChip(gap: levelGap),
          note: level?.moyenneNiveau == null
              ? (level?.exAequo ?? false ? l10n.rclExAequo : null)
              : [
                  if (level!.exAequo) l10n.rclExAequo,
                  l10n.rclFigureLevelAverage(
                    ResultsFormat.whole(level.moyenneNiveau),
                  ),
                ].join(' · '),
        ),
      ],
    );
  }
}

/// « −1 pts vs niveau ».
class _LevelChip extends StatelessWidget {
  final double gap;

  const _LevelChip({required this.gap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ResultsDeltaChip(delta: gap, versus: l10n.rclVsLevelWord);
  }
}
