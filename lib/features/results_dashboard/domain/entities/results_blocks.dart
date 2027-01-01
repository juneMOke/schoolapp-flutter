import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// La comparaison de R11 : la cible d'avant, et les écarts en points.
class ResultsComparison extends Equatable {
  final String? cibleKey;

  /// « P3 », « E1 » : pour « -2 pts vs P3 ».
  final String code;
  final String libelle;
  final double? moyenneDeltaPts;
  final double? tauxDeltaPts;

  const ResultsComparison({
    this.cibleKey,
    required this.code,
    required this.libelle,
    this.moyenneDeltaPts,
    this.tauxDeltaPts,
  });

  @override
  List<Object?> get props => [
    cibleKey,
    code,
    libelle,
    moyenneDeltaPts,
    tauxDeltaPts,
  ];
}

/// La saisie de la case en cours (chiffre clé « Notes saisies »).
class ResultsEntryProgress extends Equatable {
  final double? percent;
  final String? cibleKey;
  final int classesEnRetard;
  final bool anneeCloturee;

  const ResultsEntryProgress({
    this.percent,
    this.cibleKey,
    this.classesEnRetard = 0,
    this.anneeCloturee = false,
  });

  @override
  List<Object?> get props => [
    percent,
    cibleKey,
    classesEnRetard,
    anneeCloturee,
  ];
}

/// Les chiffres clés (R12). `null` = pas d'élève classé, jamais 0.
class ResultsKeyFigures extends Equatable {
  final double? moyenne;
  final double? tauxReussite;
  final ResultsComparison? comparaison;
  final int elevesClasses;
  final int effectif;
  final ResultsEntryProgress saisie;

  /// Au moins 50 ; de 40 à moins de 50 ; moins de 40 (R12). `null` : un
  /// serveur d'avant la v2, jamais 0.
  final int? reussites;
  final int? proches;
  final int? enDifficulte;

  const ResultsKeyFigures({
    this.moyenne,
    this.tauxReussite,
    this.comparaison,
    required this.elevesClasses,
    required this.effectif,
    this.saisie = const ResultsEntryProgress(),
    this.reussites,
    this.proches,
    this.enDifficulte,
  });

  @override
  List<Object?> get props => [
    moyenne,
    tauxReussite,
    comparaison,
    elevesClasses,
    effectif,
    saisie,
    reussites,
    proches,
    enDifficulte,
  ];
}

/// Un point de courbe : une case non à venir.
class ResultsEvolutionPoint extends Equatable {
  final String? cibleKey;
  final String code;
  final double? moyenne;
  final double? tauxReussite;
  final bool enCours;

  const ResultsEvolutionPoint({
    this.cibleKey,
    required this.code,
    this.moyenne,
    this.tauxReussite,
    this.enCours = false,
  });

  @override
  List<Object?> get props => [cibleKey, code, moyenne, tauxReussite, enCours];
}

/// Une série : le périmètre (principale) ou un de ses parents.
class ResultsEvolutionSeries extends Equatable {
  final ResultsScope scope;
  final String? id;
  final String libelle;
  final bool principale;

  /// `null` pour l'école en rythme mixte : voir `parCycle`.
  final List<ResultsEvolutionPoint>? points;

  const ResultsEvolutionSeries({
    required this.scope,
    this.id,
    required this.libelle,
    this.principale = false,
    this.points,
  });

  @override
  List<Object?> get props => [scope, id, libelle, principale, points];
}

class ResultsEvolution extends Equatable {
  final List<ResultsEvolutionSeries> series;

  /// En rythme mixte à l'école : une série par cycle, sur sa propre frise.
  final List<ResultsEvolutionSeries>? parCycle;
  final bool unePeriodeSeulement;

  const ResultsEvolution({
    this.series = const [],
    this.parCycle,
    this.unePeriodeSeulement = false,
  });

  /// Les séries à tracer : celles du périmètre, ou celles des cycles.
  List<ResultsEvolutionSeries> get drawn => [
    for (final s in parCycle ?? series)
      if (s.points != null && s.points!.isNotEmpty) s,
  ];

  @override
  List<Object?> get props => [series, parCycle, unePeriodeSeulement];
}

/// Ce que détaille le bloc « Par niveau / par classe / par cours » (R14).
enum ResultsDetailKind {
  level('LEVEL'),
  classroom('CLASSROOM'),
  course('COURSE');

  const ResultsDetailKind(this.wire);

  final String wire;

  static ResultsDetailKind fromWire(Object? value) {
    for (final kind in values) {
      if (kind.wire == value) return kind;
    }
    return level;
  }

  /// Le périmètre où mène le toucher d'une ligne ; `null` pour un cours.
  ResultsScope? get drillScope => switch (this) {
    ResultsDetailKind.level => ResultsScope.level,
    ResultsDetailKind.classroom => ResultsScope.classroom,
    ResultsDetailKind.course => null,
  };
}

class ResultsDetailLine extends Equatable {
  final String id;
  final String libelle;
  final double? moyenne;
  final double? tauxReussite;

  /// Le maximum d'un cours sur la cible (« sur 20 par période »).
  final double? max;
  final int elevesClasses;
  final int effectif;
  final bool meilleure;

  const ResultsDetailLine({
    required this.id,
    required this.libelle,
    this.moyenne,
    this.tauxReussite,
    this.max,
    this.elevesClasses = 0,
    this.effectif = 0,
    this.meilleure = false,
  });

  @override
  List<Object?> get props => [
    id,
    libelle,
    moyenne,
    tauxReussite,
    max,
    elevesClasses,
    effectif,
    meilleure,
  ];
}

class ResultsDetailGroup extends Equatable {
  final String? cycleId;
  final String? cycleLibelle;
  final List<ResultsDetailLine> lignes;

  /// Les chiffres du cycle : la répartition « par cycle » de l'école.
  final double? moyenne;
  final double? tauxReussite;
  final int elevesClasses;
  final int effectif;

  const ResultsDetailGroup({
    this.cycleId,
    this.cycleLibelle,
    this.lignes = const [],
    this.moyenne,
    this.tauxReussite,
    this.elevesClasses = 0,
    this.effectif = 0,
  });

  @override
  List<Object?> get props => [
    cycleId,
    cycleLibelle,
    lignes,
    moyenne,
    tauxReussite,
    elevesClasses,
    effectif,
  ];
}

class ResultsDetail extends Equatable {
  final ResultsDetailKind kind;
  final List<ResultsDetailGroup> groupes;

  const ResultsDetail({
    this.kind = ResultsDetailKind.level,
    this.groupes = const [],
  });

  bool get isEmpty => groupes.every((g) => g.lignes.isEmpty);

  @override
  List<Object?> get props => [kind, groupes];
}

/// Une tranche de la répartition (R15).
class ResultsBucket extends Equatable {
  /// « 40-49 » : la clé du filtre `TRANCHE:…`.
  final String tranche;
  final double min;
  final double max;
  final int eleves;
  final double part;
  final bool procheReussite;

  const ResultsBucket({
    required this.tranche,
    required this.min,
    required this.max,
    required this.eleves,
    required this.part,
    this.procheReussite = false,
  });

  /// Sous le seuil : teinte d'alerte.
  bool below(int seuil) => max <= seuil;

  @override
  List<Object?> get props => [tranche, min, max, eleves, part, procheReussite];
}
