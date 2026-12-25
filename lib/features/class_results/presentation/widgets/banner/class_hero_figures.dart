import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de la classe (R4). Sans note, « — » et jamais 0 : zéro
/// est une vraie moyenne (Q13).
class ClassHeroFigures extends StatelessWidget {
  final ClassResultsHeader header;

  const ClassHeroFigures({super.key, required this.header});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final empty = header.vide || header.elevesClasses == 0;
    final place = empty ? null : header.placeNiveau;
    return ResultsHeroTiles(
      tiles: [
        ResultsHeroTile(
          label: l10n.rclFigureAverage,
          value: empty ? null : header.moyenne,
          unit: '%',
          delta: empty ? null : header.comparaison?.moyenneDeltaPts,
          percent: empty ? null : header.moyenne,
          color: AppColors.rdTileAverage,
          detail: header.provisoire ? l10n.rcvProvisional : l10n.rcvFinal,
        ),
        ResultsHeroTile(
          label: l10n.rclFigurePassRate,
          value: empty ? null : header.tauxReussite,
          unit: '%',
          percent: empty ? null : header.tauxReussite,
          color: AppColors.rdTileRate,
          detail: empty ? '' : l10n.rdPassing(header.reussites),
        ),
        ResultsHeroTile(
          label: l10n.rclFigureLevelPlace,
          value: place?.place.toDouble(),
          unit: place?.place == null
              ? ''
              : l10n.rcvPlaceUnit(place!.place, place.classes),
          percent: place?.place == null || place!.classes == 0
              ? null
              : 100 * (place.classes - place.place + 1) / place.classes,
          color: AppColors.orDoux,
          detail: _level(l10n, place),
        ),
        ResultsHeroTile(
          label: l10n.rclFigureRanked,
          value: header.effectif == 0 ? null : header.elevesClasses.toDouble(),
          unit: header.effectif == 0 ? '' : '/ ${header.effectif}',
          percent: header.effectif == 0
              ? null
              : 100 * header.elevesClasses / header.effectif,
          color: AppColors.rdTileEntry,
          detail: header.effectif == 0
              ? ''
              : l10n.rcvNoNotes(header.nonClasses),
        ),
      ],
    );
  }

  String _level(AppLocalizations l10n, ClassResultsLevelPlace? place) {
    if (place == null) return '';
    if (place.classes < 2) return l10n.rcvLevelAlone;
    final level = place.moyenneNiveau;
    if (level == null) return '';
    final own = header.moyenne;
    // L'écart se lit entre les deux chiffres affichés, arrondis.
    final gap = own == null ? null : own.round() - level.round();
    final detail = gap == null
        ? l10n.rcvLevelAverage(ResultsFormat.whole(level))
        : l10n.rcvLevelGap(
            ResultsFormat.whole(level),
            gap > 0 ? '+$gap' : '$gap',
          );
    return place.exAequo ? l10n.rcvTied(detail) : detail;
  }
}
