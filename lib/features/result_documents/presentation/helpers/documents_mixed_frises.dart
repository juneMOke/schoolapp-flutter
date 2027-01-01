import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// Les frises d'une école à rythmes mixtes, lues sur l'année entière.
///
/// Le serveur y ferme chaque période : à l'école, les **résultats** ne se
/// lisent que sur l'année. Un document, lui, s'imprime pour toute étape
/// commencée ; les classes de l'autre rythme sont laissées de côté (contrat
/// Documents §1). On rouvre donc ce que chaque cycle offrirait.
List<ResultsFrise> documentMixedFrises(List<ResultsFrise> frises) => [
  for (final f in frises)
    ResultsFrise(
      rythme: f.rythme,
      uniteCloture: f.uniteCloture,
      cycles: f.cycles,
      annee: f.annee,
      groupes: [
        for (final g in f.groupes)
          ResultsFriseGroup(
            cibleKey: g.cibleKey,
            libelle: g.libelle,
            statut: g.statut,
            moyenne: g.moyenne,
            tauxReussite: g.tauxReussite,
            selectionnable: g.cibleKey != null && g.cases.any(_started),
            cases: [
              for (final c in g.cases)
                ResultsFriseCase(
                  cibleKey: c.cibleKey,
                  code: c.code,
                  libelle: c.libelle,
                  statut: c.statut,
                  moyenne: c.moyenne,
                  tauxReussite: c.tauxReussite,
                  selectionnable: _started(c),
                ),
            ],
          ),
      ],
    ),
];

bool _started(ResultsFriseCase c) =>
    c.statut == ResultsStatut.cloturee || c.statut == ResultsStatut.enCours;
