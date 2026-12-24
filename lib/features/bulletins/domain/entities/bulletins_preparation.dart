import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';

/// La colonne d'une note manquante : la note de la période, l'évaluation
/// d'étape (CPL) ou l'examen.
enum PreparationColonne {
  journalier,
  evalEtape,
  examen;

  static PreparationColonne fromApi(Object? value) => switch (value) {
    'EVAL_ETAPE' => PreparationColonne.evalEtape,
    'EXAMEN' => PreparationColonne.examen,
    _ => PreparationColonne.journalier,
  };
}

/// Un cours où il manque des notes (« Français · 3 élèves »).
class PreparationCours extends Equatable {
  final String ligneBaremeId;
  final String libelle;
  final PreparationColonne colonne;
  final int eleves;

  const PreparationCours({
    required this.ligneBaremeId,
    required this.libelle,
    required this.colonne,
    required this.eleves,
  });

  @override
  List<Object?> get props => [ligneBaremeId, libelle, colonne, eleves];
}

/// Un élève incomplet et ses cours manquants (ids de ligne du barème).
class PreparationEleve extends Equatable {
  final String studentId;
  final String nom;

  /// Aucune note comptée : non classé si l'on scelle maintenant.
  final bool sansNote;
  final List<String> cours;

  final int? _cases;

  /// Les notes manquantes : un cours peut en compter deux (CPL).
  int get cases => _cases ?? cours.length;

  const PreparationEleve({
    required this.studentId,
    required this.nom,
    required this.sansNote,
    required this.cours,
    int? cases,
  }) : _cases = cases;

  @override
  List<Object?> get props => [studentId, nom, sansNote, cours, cases];
}

/// « Avant de sceller » (`GET /academics/bulletins/preparation`) : ce qui
/// manque encore pour des bulletins complets. Calculé par le serveur sur la
/// même lecture que les compteurs des cases : les nombres concordent.
class BulletinsPreparation extends Equatable {
  final int total;
  final int complets;
  final int bulletinsIncomplets;
  final int elevesSansNote;

  /// Une cible période : seul l'examen est attendu.
  final bool examen;

  /// Dans l'ordre de la grille, seulement les cours où il manque une note.
  final List<PreparationCours> parCours;

  /// Tous les élèves incomplets, par ordre alphabétique.
  final List<PreparationEleve> parEleve;

  /// Les bulletins qui recevront un numéro neuf : un rectificatif garde le
  /// sien. `null` : le serveur ne le dit pas.
  final int? aNumeroter;

  /// Les notes manquantes que le scellement comptera 0.
  final int notesAZero;

  /// Les cours dont personne n'a l'examen : ils empêchent de sceller.
  final List<BulletinExamenManquant> examensManquants;

  const BulletinsPreparation({
    required this.total,
    required this.complets,
    required this.bulletinsIncomplets,
    required this.elevesSansNote,
    this.examen = false,
    this.parCours = const [],
    this.parEleve = const [],
    this.aNumeroter,
    this.notesAZero = 0,
    this.examensManquants = const [],
  });

  /// Les bulletins qui recevront un numéro, à défaut tous.
  int get numerotes => aNumeroter ?? total;

  /// Les cours où il manque au moins une note.
  int get coursIncomplets => {for (final c in parCours) c.ligneBaremeId}.length;

  /// Le libellé d'un cours de la préparation, par son id.
  String? libelleDe(String ligneBaremeId) => parCours
      .where((c) => c.ligneBaremeId == ligneBaremeId)
      .firstOrNull
      ?.libelle;

  /// L'élève incomplet de cet id, s'il l'est.
  PreparationEleve? eleve(String? studentId) =>
      parEleve.where((e) => e.studentId == studentId).firstOrNull;

  @override
  List<Object?> get props => [
    total,
    complets,
    bulletinsIncomplets,
    elevesSansNote,
    examen,
    parCours,
    parEleve,
    aNumeroter,
    notesAZero,
    examensManquants,
  ];
}
