import 'package:equatable/equatable.dart';

/// Un élève classé (meilleurs, listes, palmarès d'école). Nom, post-nom,
/// prénom séparés : l'écran les pose dans l'ordre de l'école.
class ResultsStudent extends Equatable {
  final String studentId;
  final String nom;
  final String? postnom;
  final String? prenom;
  final String? classroomId;
  final String? classe;
  final String? levelId;
  final String? niveau;

  /// `null` = non classé.
  final int? place;
  final bool exAequo;
  final double? pourcentage;
  final double? deltaPts;

  const ResultsStudent({
    required this.studentId,
    required this.nom,
    this.postnom,
    this.prenom,
    this.classroomId,
    this.classe,
    this.levelId,
    this.niveau,
    this.place,
    this.exAequo = false,
    this.pourcentage,
    this.deltaPts,
  });

  /// « NOM Post-nom Prénom », sans trou si un morceau manque.
  String get fullName => [
    nom,
    postnom,
    prenom,
  ].whereType<String>().where((p) => p.trim().isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    studentId,
    nom,
    postnom,
    prenom,
    classroomId,
    classe,
    levelId,
    niveau,
    place,
    exAequo,
    pourcentage,
    deltaPts,
  ];
}

/// Une classe en retard de saisie de la case en cours.
class ResultsLateClass extends Equatable {
  final String classroomId;
  final String classe;
  final double? saisiePercent;
  final int coursSansNote;

  const ResultsLateClass({
    required this.classroomId,
    required this.classe,
    this.saisiePercent,
    this.coursSansNote = 0,
  });

  @override
  List<Object?> get props => [
    classroomId,
    classe,
    saisiePercent,
    coursSansNote,
  ];
}

class ResultsWeakCourse extends Equatable {
  final String libelle;
  final double? moyenne;
  final double? tauxReussite;

  const ResultsWeakCourse({
    required this.libelle,
    this.moyenne,
    this.tauxReussite,
  });

  @override
  List<Object?> get props => [libelle, moyenne, tauxReussite];
}

/// Les classes sous la moyenne du périmètre (R15).
class ResultsBelowAverage extends Equatable {
  final int nombre;
  final double? moyenne;
  final String? plusBasse;
  final double? plusBasseMoyenne;

  const ResultsBelowAverage({
    required this.nombre,
    this.moyenne,
    this.plusBasse,
    this.plusBasseMoyenne,
  });

  @override
  List<Object?> get props => [nombre, moyenne, plusBasse, plusBasseMoyenne];
}

/// « À surveiller » (R17).
class ResultsWatch extends Equatable {
  final int sousSeuil;

  /// `null` = pas de comparaison sur la cible : la ligne ne s'affiche pas.
  final int? enBaisse;

  /// Le code de la cible comparée (« P3 ») pour « Personne depuis P3 ».
  final String? depuis;
  final List<ResultsWeakCourse> coursFaibles;
  final List<ResultsLateClass> classesEnRetard;

  /// `null` : le périmètre est une classe, ou un serveur d'avant la v2.
  final ResultsBelowAverage? classesSousMoyenne;

  const ResultsWatch({
    this.sousSeuil = 0,
    this.enBaisse,
    this.depuis,
    this.coursFaibles = const [],
    this.classesEnRetard = const [],
    this.classesSousMoyenne,
  });

  @override
  List<Object?> get props => [
    sousSeuil,
    enBaisse,
    depuis,
    coursFaibles,
    classesEnRetard,
    classesSousMoyenne,
  ];
}

/// Le filtre d'une liste d'élèves (§3 du contrat).
class ResultsStudentFilter extends Equatable {
  final String wire;

  const ResultsStudentFilter._(this.wire);

  static ResultsStudentFilter bucket(String tranche) =>
      ResultsStudentFilter._('TRANCHE:$tranche');
  static const belowThreshold = ResultsStudentFilter._('SOUS_SEUIL');
  static const dropping = ResultsStudentFilter._('EN_BAISSE');
  static const unranked = ResultsStudentFilter._('NON_CLASSES');
  static const passing = ResultsStudentFilter._('REUSSITE');
  static const near = ResultsStudentFilter._('PROCHES');
  static const struggling = ResultsStudentFilter._('EN_DIFFICULTE');

  /// Tous les élèves classés. Le contrat n'a pas ce filtre : la liste réunit
  /// les trois tranches de [rankedParts], sans recouvrement.
  static const ranked = ResultsStudentFilter._('CLASSES');
  static const rankedParts = [passing, near, struggling];

  bool get isDropping => this == dropping;

  /// La tranche d'un filtre `TRANCHE:…`, sinon `null`.
  String? get tranche =>
      wire.startsWith('TRANCHE:') ? wire.substring('TRANCHE:'.length) : null;

  @override
  List<Object?> get props => [wire];
}

/// Une page de la liste (§3).
class ResultsStudentsPage extends Equatable {
  final String? comparaisonLibelle;
  final int total;
  final int page;
  final int size;
  final List<ResultsStudent> eleves;

  const ResultsStudentsPage({
    this.comparaisonLibelle,
    required this.total,
    required this.page,
    required this.size,
    this.eleves = const [],
  });

  bool get hasMore => (page + 1) * size < total;

  @override
  List<Object?> get props => [comparaisonLibelle, total, page, size, eleves];
}
