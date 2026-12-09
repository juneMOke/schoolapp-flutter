import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

/// Une cible offerte au périmètre (`entete.ciblesOffertes`).
class ResultsCibleOption extends Equatable {
  final String cibleKey;
  final String? code;
  final String libelle;
  final ResultsStatut statut;

  const ResultsCibleOption({
    required this.cibleKey,
    this.code,
    required this.libelle,
    required this.statut,
  });

  /// Une cible à venir n'est jamais sélectionnable (A4).
  bool get selectable => statut != ResultsStatut.aVenir;

  @override
  List<Object?> get props => [cibleKey, code, libelle, statut];
}

/// L'en-tête : ce que la réponse décrit **réellement** — la question posée
/// peut avoir été remplacée par le défaut du serveur.
class ResultsHeader extends Equatable {
  /// Le seuil fixe du contrat (50 %, sans réglage).
  static const defaultSeuil = 50;

  final String anneeScolaire;
  final ResultsScope scope;
  final String? scopeId;
  final String scopeLibelle;
  final String cibleKey;
  final String cibleLibelle;
  final ResultsStatut cibleStatut;
  final bool provisoire;
  final int effectif;

  /// Le nombre d'**élèves** classés (jamais de salles).
  final int elevesClasses;
  final int nonClasses;

  /// Le % de notes saisies de la case de saisie ; `null` sans case en cours.
  final double? saisiePercent;

  /// La case de saisie quand il n'y en a qu'une ; `null` sinon.
  final String? saisieCibleKey;
  final int seuil;
  final bool rythmesMixtes;
  final List<ResultsCibleOption> ciblesOffertes;

  /// Aucune note de l'année : la page montre l'état vide.
  final bool vide;

  /// Le jour de Kinshasa (AAAA-MM-JJ) qui a servi aux statuts.
  final String? aujourdhui;
  final DateTime? situationAt;

  const ResultsHeader({
    required this.anneeScolaire,
    required this.scope,
    this.scopeId,
    required this.scopeLibelle,
    required this.cibleKey,
    required this.cibleLibelle,
    required this.cibleStatut,
    this.provisoire = false,
    required this.effectif,
    required this.elevesClasses,
    required this.nonClasses,
    this.saisiePercent,
    this.saisieCibleKey,
    this.seuil = defaultSeuil,
    this.rythmesMixtes = false,
    this.ciblesOffertes = const [],
    this.vide = false,
    this.aujourdhui,
    this.situationAt,
  });

  /// La question à laquelle cette réponse répond : celle que l'adresse doit
  /// porter.
  ResultsQuestion get question =>
      ResultsQuestion(cibleKey: cibleKey, scope: scope, scopeId: scopeId);

  ResultsCibleOption? option(String? key) {
    for (final option in ciblesOffertes) {
      if (option.cibleKey == key) return option;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    anneeScolaire,
    scope,
    scopeId,
    scopeLibelle,
    cibleKey,
    cibleLibelle,
    cibleStatut,
    provisoire,
    effectif,
    elevesClasses,
    nonClasses,
    saisiePercent,
    saisieCibleKey,
    seuil,
    rythmesMixtes,
    ciblesOffertes,
    vide,
    aujourdhui,
    situationAt,
  ];
}
