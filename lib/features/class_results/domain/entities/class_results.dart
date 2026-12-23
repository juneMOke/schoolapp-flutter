import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// Résultats ▸ Résultats par classe : `GET /academics/resultats-classe`
/// (§3 du contrat). Tout est calculé par le serveur ; la tablette trie,
/// filtre et dérive les repères, jamais une moyenne ni un rang.
class ClassResults extends Equatable {
  final ClassResultsHeader entete;
  final ResultsFrise frise;
  final List<ResultsBucket> repartition;
  final List<ClassResultsColumn> colonnes;
  final List<ClassResultsCourse> cours;
  final List<ClassResultsStep> parcours;
  final List<ClassResultsStudent> eleves;

  /// Les classes du niveau, celle de la page comprise, dans l'ordre de
  /// l'école : les pastilles du bandeau.
  final List<ClassResultsLevelClass> classesNiveau;

  /// L'heure d'une copie montrée hors ligne ; `null` = réponse du serveur.
  final DateTime? cachedAt;

  const ClassResults({
    required this.entete,
    required this.frise,
    this.repartition = const [],
    this.colonnes = const [],
    this.cours = const [],
    this.parcours = const [],
    this.eleves = const [],
    this.classesNiveau = const [],
    this.cachedAt,
  });

  ClassResults cached(DateTime at) => ClassResults(
    entete: entete,
    frise: frise,
    repartition: repartition,
    colonnes: colonnes,
    cours: cours,
    parcours: parcours,
    eleves: eleves,
    classesNiveau: classesNiveau,
    cachedAt: at,
  );

  List<ClassResultsStudent> get classes => [
    for (final e in eleves)
      if (!e.nonClasse) e,
  ];

  @override
  List<Object?> get props => [
    entete,
    frise,
    repartition,
    colonnes,
    cours,
    parcours,
    eleves,
    classesNiveau,
    cachedAt,
  ];
}

enum ClassResultsColumnType {
  sousPeriode('SOUS_PERIODE'),
  examen('EXAMEN'),
  periode('PERIODE'),
  unknown('');

  const ClassResultsColumnType(this.wire);
  final String wire;

  static ClassResultsColumnType fromWire(Object? value) {
    for (final type in values) {
      if (type != unknown && type.wire == value) return type;
    }
    return unknown;
  }
}

/// Une colonne du classement : une sous-période (P3), l'examen d'un groupe
/// (« Ex. T2 », avec `saisis` / `total`) ou un groupe sur l'année (T1).
class ClassResultsColumn extends Equatable {
  final String cle;
  final ClassResultsColumnType type;
  final String code;
  final String libelle;
  final ResultsStatut statut;
  final bool fige;
  final int? saisis;
  final int? total;

  const ClassResultsColumn({
    required this.cle,
    required this.type,
    required this.code,
    required this.libelle,
    required this.statut,
    this.fige = false,
    this.saisis,
    this.total,
  });

  bool get isExam => type == ClassResultsColumnType.examen;

  /// Examen dont tous les cours ne sont pas rendus : en-tête ocre.
  bool get incomplete =>
      isExam && saisis != null && total != null && saisis! < total!;

  @override
  List<Object?> get props => [
    cle,
    type,
    code,
    libelle,
    statut,
    fige,
    saisis,
    total,
  ];
}

/// Un cours de la classe sur la cible (clé `ligneBaremeId`).
class ClassResultsCourse extends Equatable {
  final String ligneBaremeId;
  final String libelle;
  final String libelleCourt;
  final String? partie;
  final double? max;
  final double? moyenneClasse;
  final int sousLaMoitie;
  final String? brancheId;

  /// Le nom de l'enseignant du cours ; `null` = personne d'affecté.
  final String? enseignant;

  /// La part des élèves à 50 % ou plus dans le cours.
  final double? tauxReussite;

  /// Les élèves classés comptés dans le cours.
  final int elevesNotes;

  /// La même branche dans toutes les classes du niveau ; `null` tant que
  /// moins de deux classes y ont une note.
  final double? moyenneNiveau;
  final double? ecartNiveau;

  const ClassResultsCourse({
    required this.ligneBaremeId,
    required this.libelle,
    required this.libelleCourt,
    this.partie,
    this.max,
    this.moyenneClasse,
    this.sousLaMoitie = 0,
    this.brancheId,
    this.enseignant,
    this.tauxReussite,
    this.elevesNotes = 0,
    this.moyenneNiveau,
    this.ecartNiveau,
  });

  @override
  List<Object?> get props => [
    ligneBaremeId,
    libelle,
    libelleCourt,
    partie,
    max,
    moyenneClasse,
    sousLaMoitie,
    brancheId,
    enseignant,
    tauxReussite,
    elevesNotes,
    moyenneNiveau,
    ecartNiveau,
  ];
}

/// Une classe du niveau sur la même étape. Sans barème ou sans cette étape,
/// [moyenne] et [provisoire] sont `null`.
class ClassResultsLevelClass extends Equatable {
  final String classroomId;
  final String classe;
  final double? moyenne;
  final int elevesClasses;
  final int effectif;
  final bool? provisoire;

  const ClassResultsLevelClass({
    required this.classroomId,
    required this.classe,
    this.moyenne,
    this.elevesClasses = 0,
    this.effectif = 0,
    this.provisoire,
  });

  @override
  List<Object?> get props => [
    classroomId,
    classe,
    moyenne,
    elevesClasses,
    effectif,
    provisoire,
  ];
}

/// Une case de l'année (P1…P6, E1…E4) : l'abscisse du parcours.
class ClassResultsStep extends Equatable {
  final String cibleKey;
  final String code;
  final ResultsStatut statut;

  const ClassResultsStep({
    required this.cibleKey,
    required this.code,
    required this.statut,
  });

  @override
  List<Object?> get props => [cibleKey, code, statut];
}

/// L'évolution d'un élève par rapport à `entete.comparaison`. Chaque champ
/// est `null` si l'élève n'était pas classé à l'étape précédente.
class ClassResultsEvolution extends Equatable {
  final int? placePrecedente;
  final double? pourcentagePrecedent;
  final double? deltaPts;

  /// Positif = places gagnées.
  final int? deltaPlaces;

  const ClassResultsEvolution({
    this.placePrecedente,
    this.pourcentagePrecedent,
    this.deltaPts,
    this.deltaPlaces,
  });

  @override
  List<Object?> get props => [
    placePrecedente,
    pourcentagePrecedent,
    deltaPts,
    deltaPlaces,
  ];
}

/// Une ligne du classement. Non classé : `place`, `pourcentage`, `mention`
/// et `evolution` à `null`.
class ClassResultsStudent extends Equatable {
  final ClassResultsIdentity identite;
  final bool nonClasse;
  final double? pourcentage;
  final int? place;
  final bool exAequo;
  final ResultsMention? mention;
  final Map<String, double?> colonnes;
  final ClassResultsEvolution? evolution;

  /// Aligné sur `ClassResults.parcours` ; `null` = case à venir ou sans note.
  final List<double?> parcours;

  /// Clé `ligneBaremeId` ; absente = rien de compté dans ce cours.
  final Map<String, double> parCours;

  const ClassResultsStudent({
    required this.identite,
    this.nonClasse = false,
    this.pourcentage,
    this.place,
    this.exAequo = false,
    this.mention,
    this.colonnes = const {},
    this.evolution,
    this.parcours = const [],
    this.parCours = const {},
  });

  String get studentId => identite.studentId;

  @override
  List<Object?> get props => [
    identite,
    nonClasse,
    pourcentage,
    place,
    exAequo,
    mention,
    colonnes,
    evolution,
    parcours,
    parCours,
  ];
}
