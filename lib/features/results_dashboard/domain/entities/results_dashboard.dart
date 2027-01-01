import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_school.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

/// Résultats ▸ Tableau de bord : une seule réponse du serveur
/// (`GET /academics/tableau-de-bord`) pour toute la page — chiffres, frise,
/// courbes, listes —, sur les mêmes paramètres (règle 14).
class ResultsDashboard extends Equatable {
  final ResultsHeader entete;
  final List<ResultsFrise> frises;
  final ResultsKeyFigures chiffresCles;
  final ResultsEvolution evolution;
  final ResultsDetail detail;
  final List<ResultsBucket> repartition;
  final List<ResultsStudent> meilleurs;
  final ResultsWatch aSurveiller;

  /// Le bandeau, toujours sur toute l'école ; `null` : serveur d'avant la v2.
  final ResultsSchool? ecole;

  /// Les classes par taux de réussite ; vide quand le périmètre est une classe.
  final List<ResultsRankedClass> classement;

  /// Posée quand la réponse vient de la dernière photo de l'appareil (hors
  /// ligne) : l'heure où le serveur l'avait donnée.
  final DateTime? cachedAt;

  const ResultsDashboard({
    required this.entete,
    this.frises = const [],
    required this.chiffresCles,
    this.evolution = const ResultsEvolution(),
    this.detail = const ResultsDetail(),
    this.repartition = const [],
    this.meilleurs = const [],
    this.aSurveiller = const ResultsWatch(),
    this.ecole,
    this.classement = const [],
    this.cachedAt,
  });

  ResultsDashboard cached(DateTime at) => ResultsDashboard(
    entete: entete,
    frises: frises,
    chiffresCles: chiffresCles,
    evolution: evolution,
    detail: detail,
    repartition: repartition,
    meilleurs: meilleurs,
    aSurveiller: aSurveiller,
    ecole: ecole,
    classement: classement,
    cachedAt: at,
  );

  /// Toutes les cases de toutes les frises.
  Iterable<ResultsFriseCase> get allCases sync* {
    for (final frise in frises) {
      yield* frise.cases;
    }
  }

  /// La case ou le groupe de la cible, pour son libellé et son statut.
  ResultsFriseCase? caseOf(String? key) {
    for (final c in allCases) {
      if (c.cibleKey == key) return c;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    entete,
    frises,
    chiffresCles,
    evolution,
    detail,
    repartition,
    meilleurs,
    aSurveiller,
    ecole,
    classement,
    cachedAt,
  ];
}
