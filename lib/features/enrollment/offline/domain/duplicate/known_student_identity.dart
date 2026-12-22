import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_source.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';

/// Une identité **déjà connue de la tablette**, telle que le corpus local la
/// rend — avant tout rapprochement.
///
/// C'est la matière première de la sonde : le DAO la produit, le usecase la
/// confronte à la saisie. Elle ne porte donc **aucun niveau** : dire à quel
/// point elle ressemble à la saisie n'est pas son travail.
class KnownStudentIdentity extends Equatable {
  final String studentId;

  /// Dossier d'inscription qui porte cette identité. `null` pour la cohorte
  /// N-1 : le dossier de l'an dernier n'est pas dans `enrollments`, seule
  /// l'identité de l'élève y est descendue.
  final String? enrollmentId;

  final EnrollmentIdentity identity;
  final EnrollmentDuplicateSource source;

  /// Désactivation ouverte du dossier de l'année (R19), sinon `null`.
  final DateTime? suspendedAt;
  final String? classroomName;

  /// v2.2 : de quoi comparer « Dossier existant / Votre saisie » et choisir
  /// le geste (brouillon ou inscrit). `null` pour la cohorte N-1.
  final KnownDossierDetails? details;

  const KnownStudentIdentity({
    required this.studentId,
    required this.identity,
    required this.source,
    this.enrollmentId,
    this.suspendedAt,
    this.classroomName,
    this.details,
  });

  @override
  List<Object?> get props => [
    studentId,
    enrollmentId,
    identity,
    source,
    suspendedAt,
    classroomName,
    details,
  ];
}

/// Ce que dit le dossier de l'année d'un élève retrouvé (v2.2, R6).
class KnownDossierDetails extends Equatable {
  /// Brouillon pas encore confirmé (`sync_status = DRAFT`).
  final bool isDraft;
  final String? matriculationNumber;

  /// `MALE` | `FEMALE` | `OTHER`.
  final String? gender;
  final String? birthPlace;
  final String? levelName;
  final String? levelGroupName;

  /// `yyyy-MM-dd`.
  final String? enrollmentDate;

  /// « ILUNGA NSIMBA Joseph · +243 … », le premier tuteur.
  final String? guardianLine;

  const KnownDossierDetails({
    required this.isDraft,
    this.matriculationNumber,
    this.gender,
    this.birthPlace,
    this.levelName,
    this.levelGroupName,
    this.enrollmentDate,
    this.guardianLine,
  });

  @override
  List<Object?> get props => [
    isDraft,
    matriculationNumber,
    gender,
    birthPlace,
    levelName,
    levelGroupName,
    enrollmentDate,
    guardianLine,
  ];
}
