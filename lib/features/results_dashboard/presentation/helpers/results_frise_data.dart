import 'package:school_app_flutter/core/components/results/results_frise_cell.dart';
import 'package:school_app_flutter/core/components/results/results_frise_view.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La frise du serveur, écrite pour la frise du socle : la moyenne en grand,
/// la jauge de réussite, le statut en bas.
abstract final class ResultsFriseData {
  static List<ResultsFriseGroupData> groupsOf(
    AppLocalizations l10n,
    ResultsFrise frise,
  ) => [
    for (final g in frise.groupes)
      ResultsFriseGroupData(
        key: g.cibleKey,
        pickable: g.selectionnable,
        title: g.libelle,
        trailing: g.moyenne == null
            ? '—'
            : '${ResultsFormat.whole(g.moyenne)} %',
        trailingMuted: g.moyenne == null,
        cells: [for (final c in g.cases) _cell(l10n, c)],
      ),
  ];

  static ResultsFriseCellData _cell(
    AppLocalizations l10n,
    ResultsFriseCase cell,
  ) => ResultsFriseCellData(
    key: cell.cibleKey,
    code: cell.code,
    semanticsLabel:
        '${cell.libelle}, ${ResultsFormat.statut(l10n, cell.statut)}',
    value: cell.moyenne,
    format: (v) => '${ResultsFormat.whole(v)}%',
    gauge: cell.tauxReussite,
    gaugeColor: cell.statut == ResultsStatut.enCours
        ? AppColors.warning
        : AppColors.vertSavane,
    footer: switch (cell.statut) {
      ResultsStatut.aVenir => l10n.rtbFriseUpcoming,
      ResultsStatut.enCours =>
        cell.tauxReussite == null
            ? l10n.rtbStatutCurrent
            : l10n.rtbFriseRateCurrent(ResultsFormat.whole(cell.tauxReussite)),
      _ =>
        cell.tauxReussite == null
            ? '—'
            : l10n.rtbFriseRate(ResultsFormat.whole(cell.tauxReussite)),
    },
    icon: ResultsFormat.statutIcon(cell.statut),
    iconInk: ResultsFormat.statutColors(cell.statut).$1,
    upcoming: cell.statut == ResultsStatut.aVenir,
    pickable: cell.selectionnable,
  );
}
