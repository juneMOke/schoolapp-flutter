import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

/// La fiche d'un élève : `GET /resultats-classe/eleves/{id}` (§4 du contrat).
class ClassResultsSheet extends Equatable {
  final ClassResultsHeader entete;
  final ClassResultsSheetStudent eleve;
  final List<ClassResultsProgressPoint> progression;
  final List<ClassResultsSheetCourse> cours;
  final bool bulletinScelle;
  final String? bulletinId;

  const ClassResultsSheet({
    required this.entete,
    required this.eleve,
    this.progression = const [],
    this.cours = const [],
    this.bulletinScelle = false,
    this.bulletinId,
  });

  @override
  List<Object?> get props => [
    entete,
    eleve,
    progression,
    cours,
    bulletinScelle,
    bulletinId,
  ];
}

class ClassResultsSheetStudent extends Equatable {
  final ClassResultsIdentity identite;
  final bool nonClasse;
  final double? pourcentage;
  final int? place;
  final bool exAequo;

  /// Les élèves classés de la classe : « 2 / 10 ».
  final int classes;
  final ResultsMention? mention;
  final double? ecartClasse;
  final ClassResultsEvolution? evolution;

  const ClassResultsSheetStudent({
    required this.identite,
    this.nonClasse = false,
    this.pourcentage,
    this.place,
    this.exAequo = false,
    this.classes = 0,
    this.mention,
    this.ecartClasse,
    this.evolution,
  });

  @override
  List<Object?> get props => [
    identite,
    nonClasse,
    pourcentage,
    place,
    exAequo,
    classes,
    mention,
    ecartClasse,
    evolution,
  ];
}

/// Une case de l'année : l'élève, la classe et sa place.
class ClassResultsProgressPoint extends Equatable {
  final String cibleKey;
  final String code;
  final ResultsStatut statut;
  final double? pourcentage;
  final double? moyenneClasse;
  final int? place;
  final int classes;

  const ClassResultsProgressPoint({
    required this.cibleKey,
    required this.code,
    required this.statut,
    this.pourcentage,
    this.moyenneClasse,
    this.place,
    this.classes = 0,
  });

  @override
  List<Object?> get props => [
    cibleKey,
    code,
    statut,
    pourcentage,
    moyenneClasse,
    place,
    classes,
  ];
}

/// Points obtenus sur le maximum ; `0` est un vrai zéro.
class ClassResultsScore extends Equatable {
  final double obtenu;
  final double max;

  const ClassResultsScore({required this.obtenu, required this.max});

  @override
  List<Object?> get props => [obtenu, max];
}

class ClassResultsSheetCourse extends Equatable {
  final String ligneBaremeId;
  final String libelle;
  final String libelleCourt;
  final String? partie;

  /// Les clés de `ClassResults.colonnes` pour la même cible ; `null` = rien
  /// de compté (examen ouvert non saisi, case à venir).
  final Map<String, ClassResultsScore?> colonnes;
  final double? pourcentage;
  final double? moyenneClasse;

  const ClassResultsSheetCourse({
    required this.ligneBaremeId,
    required this.libelle,
    required this.libelleCourt,
    this.partie,
    this.colonnes = const {},
    this.pourcentage,
    this.moyenneClasse,
  });

  @override
  List<Object?> get props => [
    ligneBaremeId,
    libelle,
    libelleCourt,
    partie,
    colonnes,
    pourcentage,
    moyenneClasse,
  ];
}
