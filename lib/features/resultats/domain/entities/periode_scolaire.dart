import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

/// Grande période scolaire (trimestre / semestre) d'une classe.
///
/// [id] est le `periodeScolaireId` exigé par les endpoints résultats. [ordre]
/// (1..N) pilote le libellé T{n} / S{n}. [decoupage] provient du `periodType`
/// (SEMESTER/TRIMESTER, `null` → unknown). [libelle] est synthétisé côté serveur
/// (« Semestre 1 »…), prêt à afficher. [courant] marque la période contenant
/// aujourd'hui (auto-sélection ; `false` partout = normal hors année scolaire).
/// [startDate] / [endDate] sont des dates pures (bornes, `null` possible).
class PeriodeScolaire extends Equatable {
  final String id;
  final int ordre;
  final Decoupage decoupage;
  final StatutPeriode statut;
  final String? libelle;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool courant;

  /// Par étape (CPL) : pas de bulletin ni de palmarès de période ; ses
  /// étapes se montrent à plat.
  final UniteBulletin unite;

  /// Ses étapes, pour choisir une portée plus fine (palmarès) ; vide d'un
  /// serveur plus ancien.
  final List<SousPeriodeResume> sousPeriodes;

  /// Ses bulletins de période (jamais d'une classe par étape).
  final Scellement scellement;

  /// Le nombre de bulletins de période en vigueur.
  final int bulletinsScelles;

  /// La clôture de ses bulletins qui tourne sur le serveur, s'il y en a une.
  final ClotureEnCours? clotureEnCours;

  /// Ses bulletins encore incomplets (élèves actifs non scellés avec au moins
  /// une case attendue vide) ; `null` : cible à venir ou entièrement scellée.
  final int? bulletinsIncomplets;

  /// Parmi eux, ceux qui n'ont aucune note comptée : non classés si l'on
  /// scelle maintenant. `null` comme [bulletinsIncomplets].
  final int? elevesSansNote;

  /// Le jour du scellement de ses bulletins, si le serveur le donne.
  final DateTime? scelleLe;

  const PeriodeScolaire({
    required this.id,
    required this.ordre,
    required this.decoupage,
    required this.statut,
    this.libelle,
    this.startDate,
    this.endDate,
    this.courant = false,
    this.unite = UniteBulletin.periode,
    this.sousPeriodes = const [],
    this.scellement = Scellement.aucun,
    this.bulletinsScelles = 0,
    this.clotureEnCours,
    this.bulletinsIncomplets,
    this.elevesSansNote,
    this.scelleLe,
  });

  @override
  List<Object?> get props => [
    id,
    ordre,
    decoupage,
    statut,
    libelle,
    startDate,
    endDate,
    courant,
    unite,
    sousPeriodes,
    scellement,
    bulletinsScelles,
    clotureEnCours,
    bulletinsIncomplets,
    elevesSansNote,
    scelleLe,
  ];
}

/// Une étape d'une période, nommée par la grille de la classe.
class SousPeriodeResume extends Equatable {
  final String id;
  final int ordre;
  final IntituleColonne? intitule;
  final StatutPeriode statut;

  /// Ses bulletins d'étape (classe par étape seulement).
  final Scellement scellement;
  final int bulletinsScelles;
  final ClotureEnCours? clotureEnCours;

  /// Voir [PeriodeScolaire.bulletinsIncomplets].
  final int? bulletinsIncomplets;
  final int? elevesSansNote;

  /// Le jour du scellement de ses bulletins, si le serveur le donne.
  final DateTime? scelleLe;

  const SousPeriodeResume({
    required this.id,
    required this.ordre,
    required this.statut,
    this.intitule,
    this.scellement = Scellement.aucun,
    this.bulletinsScelles = 0,
    this.clotureEnCours,
    this.bulletinsIncomplets,
    this.elevesSansNote,
    this.scelleLe,
  });

  @override
  List<Object?> get props => [
    id,
    ordre,
    intitule,
    statut,
    scellement,
    bulletinsScelles,
    clotureEnCours,
    bulletinsIncomplets,
    elevesSansNote,
    scelleLe,
  ];
}
