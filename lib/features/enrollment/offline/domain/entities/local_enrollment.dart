import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';

/// Dossier d'inscription lu depuis sqflite.
class LocalEnrollment extends Equatable {
  final String id;
  final String studentId;
  final EnrollmentType enrollmentType;
  final OfflineEnrollmentStatus status;
  final String academicYearId;
  final String? schoolLevelId;
  final String? schoolLevelGroupId;
  final String enrollmentDate;
  final String? enrollmentCode;

  /// Le matricule de l'élève pour CETTE année (« GO-M1-000014 »), `null` tant
  /// que le serveur n'a rien accusé ou quand le niveau est hors catalogue.
  final String? annualMatriculationNumber;
  final String? previousSchoolName;
  final String? previousAcademicYear;
  final String? previousSchoolLevelGroup;
  final String? previousSchoolLevel;

  /// Id référentiel du niveau N-1 (distinct du texte libre
  /// [previousSchoolLevel]) — seedé pour les réinscriptions, alimente le
  /// calcul auto de la classe cible.
  final String? previousSchoolLevelId;
  final double? previousRate;
  final int? previousRank;
  final bool? validatedPreviousYear;

  /// « Ancien élève de CETTE école », déclaré au guichet. Non nullable, comme
  /// sa colonne : un dossier sans déclaration n'est pas « inconnu » mais « pas
  /// ancien ». **Distinct d'[enrollmentType]**, qui décrit le chemin technique
  /// suivi par le dossier : les deux divergent dès qu'une école démarre sur
  /// l'application, où tous ses anciens élèves entrent en NEW_ENROLLMENT.
  final bool formerStudent;

  /// Fiche santé de l'enfant (allergies, traitement en cours, conduite à
  /// tenir), portée par l'inscription et non par l'élève. Donnée de santé :
  /// jamais journalisée, jamais imprimée.
  final String? medicalNotes;
  final String? transferReason;
  final String? cancellationReason;
  final bool emitDocument;
  final SyncState syncState;
  final String? syncError;

  /// La dernière étape franchie d'un brouillon (lecture seule).
  final DraftStage? draftStage;

  /// « Première scolarisation » (Q9) : l'année précédente n'est pas un manque.
  final bool firstSchooling;

  const LocalEnrollment({
    required this.id,
    required this.studentId,
    required this.enrollmentType,
    required this.status,
    required this.academicYearId,
    this.schoolLevelId,
    this.schoolLevelGroupId,
    required this.enrollmentDate,
    this.enrollmentCode,
    this.annualMatriculationNumber,
    this.previousSchoolName,
    this.previousAcademicYear,
    this.previousSchoolLevelGroup,
    this.previousSchoolLevel,
    this.previousSchoolLevelId,
    this.previousRate,
    this.previousRank,
    this.validatedPreviousYear,
    this.formerStudent = false,
    this.medicalNotes,
    this.transferReason,
    this.cancellationReason,
    this.emitDocument = true,
    this.syncState = SyncState.pendingSync,
    this.syncError,
    this.draftStage,
    this.firstSchooling = false,
  });

  @override
  List<Object?> get props => [
    id,
    studentId,
    enrollmentType,
    status,
    academicYearId,
    schoolLevelId,
    schoolLevelGroupId,
    enrollmentDate,
    enrollmentCode,
    annualMatriculationNumber,
    previousSchoolName,
    previousAcademicYear,
    previousSchoolLevelGroup,
    previousSchoolLevel,
    previousSchoolLevelId,
    previousRate,
    previousRank,
    validatedPreviousYear,
    formerStudent,
    medicalNotes,
    transferReason,
    cancellationReason,
    emitDocument,
    syncState,
    syncError,
    draftStage,
    firstSchooling,
  ];
}
