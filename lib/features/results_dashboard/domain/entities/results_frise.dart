import 'package:equatable/equatable.dart';

/// Le statut d'une case (période, étape) ou d'un groupe (trimestre, semestre,
/// année) — un seul pour toute l'app (R21) : celui que pose le scellement.
enum ResultsStatut {
  cloturee('CLOTUREE'),
  enCours('EN_COURS'),

  /// Un groupe qui contient une case non clôturée.
  provisoire('PROVISOIRE'),
  aVenir('A_VENIR'),

  /// Un statut que cette version ne connaît pas : affiché neutre.
  unknown('');

  const ResultsStatut(this.wire);

  final String wire;

  static ResultsStatut fromWire(Object? value) {
    for (final statut in values) {
      if (statut != unknown && statut.wire == value) return statut;
    }
    return unknown;
  }

  bool get isClosed => this == cloturee;
}

/// Le rythme d'une frise : trimestres, semestres, ou étapes à plat (CPL).
enum ResultsRythme {
  trimester('TRIMESTER'),
  semester('SEMESTER'),
  etape('ETAPE'),
  unknown('');

  const ResultsRythme(this.wire);

  final String wire;

  static ResultsRythme fromWire(Object? value) {
    for (final rythme in values) {
      if (rythme != unknown && rythme.wire == value) return rythme;
    }
    return unknown;
  }
}

/// Un cycle nommé par le serveur (frise, ligne de clôture).
class ResultsCycleRef extends Equatable {
  final String id;
  final String libelle;

  const ResultsCycleRef({required this.id, required this.libelle});

  @override
  List<Object?> get props => [id, libelle];
}

/// Une case de la frise : une période ou une étape.
class ResultsFriseCase extends Equatable {
  final String cibleKey;

  /// « P4 », « E2 ».
  final String code;
  final String libelle;
  final ResultsStatut statut;
  final double? moyenne;
  final double? tauxReussite;
  final bool selectionnable;

  const ResultsFriseCase({
    required this.cibleKey,
    required this.code,
    required this.libelle,
    required this.statut,
    this.moyenne,
    this.tauxReussite,
    this.selectionnable = false,
  });

  @override
  List<Object?> get props => [
    cibleKey,
    code,
    libelle,
    statut,
    moyenne,
    tauxReussite,
    selectionnable,
  ];
}

/// Un groupe de la frise : un trimestre, un semestre — ou, en étapes, le seul
/// groupe sans clé, sans libellé ni statut (§2.2).
class ResultsFriseGroup extends Equatable {
  final String? cibleKey;
  final String? libelle;
  final ResultsStatut? statut;
  final double? moyenne;
  final double? tauxReussite;
  final bool selectionnable;
  final List<ResultsFriseCase> cases;

  const ResultsFriseGroup({
    this.cibleKey,
    this.libelle,
    this.statut,
    this.moyenne,
    this.tauxReussite,
    this.selectionnable = false,
    this.cases = const [],
  });

  @override
  List<Object?> get props => [
    cibleKey,
    libelle,
    statut,
    moyenne,
    tauxReussite,
    selectionnable,
    cases,
  ];
}

/// L'année entière d'un rythme : la dernière case de la frise (v2).
class ResultsFriseYear extends Equatable {
  final String cibleKey;
  final ResultsStatut statut;
  final double? moyenne;
  final double? tauxReussite;
  final bool selectionnable;

  const ResultsFriseYear({
    required this.cibleKey,
    required this.statut,
    this.moyenne,
    this.tauxReussite,
    this.selectionnable = false,
  });

  @override
  List<Object?> get props => [
    cibleKey,
    statut,
    moyenne,
    tauxReussite,
    selectionnable,
  ];
}

/// Une frise par rythme ; en rythme mixte à l'école, plusieurs.
class ResultsFrise extends Equatable {
  final ResultsRythme rythme;

  /// `PERIODE` ou `ETAPE` : ce que la clôture scelle.
  final String uniteCloture;
  final List<ResultsCycleRef> cycles;
  final List<ResultsFriseGroup> groupes;

  /// `null` : un serveur d'avant la v2.
  final ResultsFriseYear? annee;

  const ResultsFrise({
    required this.rythme,
    required this.uniteCloture,
    this.cycles = const [],
    this.groupes = const [],
    this.annee,
  });

  /// Toutes les frises sont en étapes : l'école ne connaît pas de période.
  static bool allStages(List<ResultsFrise> frises) =>
      frises.isNotEmpty && frises.every((f) => f.isFlat);

  /// Les étapes à plat : un groupe sans clé.
  bool get isFlat => rythme == ResultsRythme.etape;

  List<ResultsFriseCase> get cases => [
    for (final group in groupes) ...group.cases,
  ];

  @override
  List<Object?> get props => [rythme, uniteCloture, cycles, groupes, annee];
}
