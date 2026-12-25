import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/features/palmares/domain/entities/palmares_proclamation.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de l'état : ce qui est prêt ([done]), ou ce qui bloque.
typedef PalmaresCheck = ({bool done, String text});

/// Ce qui rend le palmarès définitif ou provisoire (R2). Rien n'est jugé
/// ici : le serveur dit `provisoire` et ses motifs, la frise dit les
/// périodes clôturées ; cette classe les met en phrases.
class PalmaresReadiness {
  final List<PalmaresCheck> checks;

  /// Il ne manque que des examens : la saisie peut le compléter. Sinon,
  /// c'est la clôture qui reste à faire.
  final bool examOnly;

  const PalmaresReadiness({required this.checks, required this.examOnly});

  factory PalmaresReadiness.of(
    AppLocalizations l10n,
    PalmaresProclamation proclamation,
  ) {
    final header = proclamation.entete;
    final cible = header.base.cibleKey;
    final cases = casesOf(proclamation.frises, cible);
    final closed = cases
        .where((c) => c.statut == ResultsStatut.cloturee)
        .length;
    final single = cases.length == 1 && cases.first.cibleKey == cible;
    final exams = [
      for (final m in header.blocking)
        if (m.code == ResultsMotifCode.examenIncomplet) m,
    ];
    final open = [
      for (final m in header.blocking)
        if (m.code == ResultsMotifCode.caseNonCloturee &&
            !cases.any((c) => c.cibleKey == m.cibleKey))
          m,
    ];
    final periodsDone = closed == cases.length;
    return PalmaresReadiness(
      checks: [
        if (cases.isNotEmpty)
          (
            done: periodsDone,
            text: l10n.rpvPeriodsClosed(
              closed,
              cases.length,
              ResultsUnitScope.word(
                stages: ResultsFrise.allStages(proclamation.frises),
              ),
            ),
          ),
        for (final m in exams)
          (
            done: false,
            text: m.cibleKey == cible || m.libelle == null
                ? l10n.rpvExamIn(m.saisis ?? 0, m.total ?? 0)
                : l10n.rpvExamInOf(m.saisis ?? 0, m.total ?? 0, m.libelle!),
          ),
        if (exams.isEmpty && periodsDone && !single && !header.provisoire)
          (done: true, text: l10n.rpvExamsDone),
        for (final m in open)
          (
            done: false,
            text: l10n.rpvToClose(m.libelle ?? header.base.cibleLibelle),
          ),
        for (final m in header.motifs)
          if (m.informative)
            (
              done: false,
              text: l10n.rclMotifUnreturned(
                m.libelle ?? '',
                (m.total ?? 0) - (m.saisis ?? 0),
              ),
            ),
      ],
      examOnly: exams.isNotEmpty && periodsDone,
    );
  }

  /// Les périodes que couvre [cible] : la sienne, celles de son trimestre,
  /// ou toutes celles de l'année.
  static List<ResultsFriseCase> casesOf(
    List<ResultsFrise> frises,
    String cible,
  ) {
    for (final frise in frises) {
      if (frise.annee?.cibleKey == cible) {
        return [for (final g in frise.groupes) ...g.cases];
      }
      for (final group in frise.groupes) {
        if (group.cibleKey == cible) return group.cases;
        for (final c in group.cases) {
          if (c.cibleKey == cible) return [c];
        }
      }
    }
    return const [];
  }
}
