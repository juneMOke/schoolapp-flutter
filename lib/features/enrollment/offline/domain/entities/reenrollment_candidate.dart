import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Candidat de **réinscription** lu localement dans `ref_previous_year_students`
/// (cohorte N-1 peuplée par le pull). Sert de **photo de départ** au brouillon
/// RE : identité + matricule (→ `source_ref`) + tuteur dénormalisé + antécédents
/// (ids). L'année cible (`academic_year_id`) n'est PAS ici — elle vient du
/// bootstrap courant au moment du seed.
class ReenrollmentCandidate extends Equatable {
  final String studentId;
  final String matriculationNumber;

  /// Le matricule de l'an dernier (« GO-P5-000676 ») : à montrer, jamais à
  /// envoyer.
  final String? annualMatriculationNumber;
  final String firstName;
  final String lastName;
  final String? surname;
  final String gender; // valeur API : MALE|FEMALE|OTHER
  final String dateOfBirth; // yyyy-MM-dd
  final String? birthPlace;
  final String? previousAcademicYearId;
  final String? previousSchoolLevelId;
  final String? previousClassroomId;
  final String? guardianName;
  final String? guardianPhone;

  /// Arriérés N-1, **par devise**. Vide = ne doit rien, dans aucune unité.
  final MoneyBag previousBalances;

  /// Fiche santé du dossier N-1. **Une proposition, pas une valeur acquise** :
  /// elle ne devient celle du nouveau dossier que si le brouillon la reprend
  /// puis la repousse dans son agrégat. Un seed qui l'ignore fait perdre à
  /// l'enfant ses allergies au changement d'année — pendant que le guichet en
  /// ligne, lui, les conserve.
  final String? medicalNotes;

  /// Libellé du niveau N-1 (résolu localement depuis [previousSchoolLevelId]
  /// via `ref_school_levels` — le backend de la cohorte ne renvoie qu'un id).
  /// `null` si le référentiel N-1 n'est plus en cache (purge).
  final String? previousSchoolLevelName;

  /// Libellé du cycle N-1 (résolu via `ref_school_level_groups`), idem.
  final String? previousSchoolLevelGroupName;

  /// Nom de l'établissement N-1 : une réinscription se fait dans la MÊME
  /// école, donc résolu depuis `ref_school` (l'école courante) plutôt que
  /// porté par la cohorte (qui n'a pas ce champ).
  final String? previousSchoolName;

  /// Classe N-1 (affectation active), `null` = non affecté (contrat v1).
  final String? previousClassroomName;

  /// Issue N-1 posée à la main (`ADJOURNED | PROMOTED | REPEATING`).
  final String? outcome;

  /// Ajourné, seconde session en attente : exclu du lot de classe (R24).
  final bool adjourned;

  /// Élève de la dernière classe de l'école (pas « attendu », R31).
  final bool lastLevel;

  /// Inscription de l'année cible déjà enregistrée au serveur.
  final String? reenrolledEnrollmentId;

  /// Inscription N-1 (cible du geste d'issue « ajourné »).
  final String? previousEnrollmentId;

  const ReenrollmentCandidate({
    required this.studentId,
    required this.matriculationNumber,
    this.annualMatriculationNumber,
    required this.firstName,
    required this.lastName,
    this.surname,
    required this.gender,
    required this.dateOfBirth,
    this.birthPlace,
    this.previousAcademicYearId,
    this.previousSchoolLevelId,
    this.previousClassroomId,
    this.guardianName,
    this.guardianPhone,
    this.previousBalances = MoneyBag.empty,
    this.medicalNotes,
    this.previousSchoolLevelName,
    this.previousSchoolLevelGroupName,
    this.previousSchoolName,
    this.previousClassroomName,
    this.outcome,
    this.adjourned = false,
    this.lastLevel = false,
    this.reenrolledEnrollmentId,
    this.previousEnrollmentId,
  });

  String get displayMatricule =>
      annualMatriculationNumber ?? matriculationNumber;

  @override
  List<Object?> get props => [
    studentId,
    matriculationNumber,
    annualMatriculationNumber,
    firstName,
    lastName,
    surname,
    gender,
    dateOfBirth,
    birthPlace,
    previousAcademicYearId,
    previousSchoolLevelId,
    previousClassroomId,
    previousClassroomName,
    outcome,
    adjourned,
    lastLevel,
    reenrolledEnrollmentId,
    previousEnrollmentId,
    guardianName,
    guardianPhone,
    previousBalances,
    medicalNotes,
    previousSchoolLevelName,
    previousSchoolLevelGroupName,
    previousSchoolName,
  ];
}

/// Une ligne de reste dû N-1 (R21) : frais et montant restant, dans sa devise.
class PreviousBalanceLine extends Equatable {
  final String chargeId;
  final String label;
  final Money remaining;

  const PreviousBalanceLine({
    required this.chargeId,
    required this.label,
    required this.remaining,
  });

  @override
  List<Object?> get props => [chargeId, label, remaining];
}
