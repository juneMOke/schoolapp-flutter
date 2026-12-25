import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/banner/results_hero_tiles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres de l'école (R3), quel que soit le filtre des onglets :
/// moyenne et réussite au temps choisi, puis la saisie de l'étape en cours —
/// ou, l'année finie, ses périodes clôturées.
class ResultsHeroFigures extends StatelessWidget {
  final ResultsDashboard dashboard;

  const ResultsHeroFigures({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    return ResultsHeroTiles(
      tiles: _tiles(
        AppLocalizations.of(context)!,
        ResultsUnitScope.of(context),
      ),
    );
  }

  List<Widget> _tiles(AppLocalizations l10n, String unit) {
    final header = dashboard.entete;
    final school = dashboard.ecole;
    final fill = school?.remplissage;
    // Aucune classe comptée : l'étape suivante n'a pas commencé.
    final none = fill != null && fill.classes == 0;
    final empty = header.vide || none;
    final upcoming =
        none &&
        (school?.frises ?? dashboard.frises)
            .expand((f) => f.cases)
            .any(
              (c) =>
                  c.cibleKey == fill.cibleKey &&
                  c.statut == ResultsStatut.aVenir,
            );
    final bare = upcoming ? l10n.rdStateUpcoming : '';
    final time = dashboard.caseOf(header.cibleKey)?.code ?? header.cibleLibelle;
    final scope = school?.cycleLibelle ?? l10n.rdWholeSchool;
    String of(String Function(String) label, String bare, String code) =>
        code.isEmpty ? bare : label(code);
    final cases = {for (final c in dashboard.allCases) c.cibleKey: c}.values;
    final closed = cases.where((c) => c.statut.isClosed).length;
    return [
      ResultsHeroTile(
        label: l10n.rdTileAverage(time),
        value: school?.moyenne,
        unit: '%',
        delta: school?.comparaison?.moyenneDeltaPts,
        percent: school?.moyenne,
        color: AppColors.rdTileAverage,
        detail: header.provisoire
            ? l10n.rdProvisional(scope)
            : l10n.rdFinal(scope),
      ),
      ResultsHeroTile(
        label: l10n.rdTilePassRate,
        value: school?.tauxReussite,
        unit: '%',
        delta: school?.comparaison?.tauxDeltaPts,
        percent: school?.tauxReussite,
        color: AppColors.rdTileRate,
        detail: school == null ? '' : l10n.rdPassing(school.reussites),
      ),
      if (fill == null && school != null)
        ResultsHeroTile(
          label: l10n.rdTileClosed(unit),
          value: closed.toDouble(),
          unit: '/ ${cases.length}',
          percent: cases.isEmpty ? null : 100 * closed / cases.length,
          color: AppColors.orDoux,
          detail: l10n.rdTileYearOver,
        )
      else
        ResultsHeroTile(
          label: of(l10n.rdTileReady, l10n.rdFigReadyClasses, fill?.code ?? ''),
          value: empty ? null : fill?.ready.toDouble(),
          unit: empty || fill == null ? '' : '/ ${fill.classes}',
          percent: empty || fill == null || fill.classes == 0
              ? null
              : 100 * fill.ready / fill.classes,
          color: AppColors.orDoux,
          detail: empty || fill == null
              ? bare
              : l10n.rdToComplete(fill.classes - fill.ready),
        ),
      if (fill == null && school != null)
        ResultsHeroTile(
          label: l10n.rtbFigureEntry,
          value: 100,
          unit: '%',
          percent: 100,
          color: AppColors.rdTileEntry,
          detail: l10n.rdTileYearClosed,
        )
      else
        ResultsHeroTile(
          label: of(l10n.rdTileEntry, l10n.rtbFigureEntry, fill?.code ?? ''),
          value: empty ? null : fill?.percent?.toDouble(),
          unit: '%',
          percent: empty ? null : fill?.percent?.toDouble(),
          color: AppColors.rdTileEntry,
          detail: empty || fill == null ? bare : l10n.rdMissing(fill.missing),
        ),
    ];
  }
}
