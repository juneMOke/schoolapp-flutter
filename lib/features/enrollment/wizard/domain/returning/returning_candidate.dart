import 'package:equatable/equatable.dart';

/// R5 : la voie d'un élève désactivé qui revient (contrat §2.2).
enum ReturnPath {
  /// Désactivé cette année : on rattache son dossier de l'année, réactivé à
  /// la confirmation.
  reactivate,

  /// Désactivé une année passée : nouvelle inscription de l'élève existant
  /// (`RE_ENROLLMENT`), sans réactivation.
  reenroll;

  static ReturnPath? fromWire(String? value) => switch (value) {
    'REACTIVATE' => ReturnPath.reactivate,
    'REENROLL' => ReturnPath.reenroll,
    _ => null,
  };
}

/// La dernière désactivation vivante de l'élève.
class ReturningDeactivation extends Equatable {
  final String enrollmentId;
  final String academicYearId;
  final String? academicYearName;

  /// Instant ISO-8601 tel que reçu.
  final String suspendedAt;

  /// Code de la liste fermée (`MEDICAL`, `FAMILY`…), ou `null`.
  final String? reason;
  final String? precision;
  final String? classroomName;

  const ReturningDeactivation({
    required this.enrollmentId,
    required this.academicYearId,
    required this.suspendedAt,
    this.academicYearName,
    this.reason,
    this.precision,
    this.classroomName,
  });

  @override
  List<Object?> get props => [
    enrollmentId,
    academicYearId,
    academicYearName,
    suspendedAt,
    reason,
    precision,
    classroomName,
  ];
}

/// Un élève de l'école, désactivé, dont l'identité répond à la saisie.
class ReturningCandidate extends Equatable {
  final String studentId;
  final String? matriculationNumber;
  final String lastName;
  final String surname;
  final String? firstName;

  /// `yyyy-MM-dd`, ou `null`.
  final String? dateOfBirth;

  /// `MALE` | `FEMALE` | `OTHER`, ou `null`.
  final String? gender;
  final ReturningDeactivation deactivation;
  final ReturnPath path;

  const ReturningCandidate({
    required this.studentId,
    required this.lastName,
    required this.surname,
    required this.deactivation,
    required this.path,
    this.matriculationNumber,
    this.firstName,
    this.dateOfBirth,
    this.gender,
  });

  /// « Tshimanga Mbombo Espérance ».
  String get displayName => [
    lastName,
    surname,
    firstName ?? '',
  ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');

  @override
  List<Object?> get props => [
    studentId,
    matriculationNumber,
    lastName,
    surname,
    firstName,
    dateOfBirth,
    gender,
    deactivation,
    path,
  ];
}
