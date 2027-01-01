import 'package:equatable/equatable.dart';

/// État d'une ligne de réinscription par classe (R23).
enum ReenrollmentBatchStatus {
  /// Enregistrée sur l'appareil, pas encore tranchée par le serveur.
  pending('PENDING'),
  applied('APPLIED'),
  alreadyEnrolled('ALREADY_ENROLLED'),
  rejected('REJECTED');

  final String wire;
  const ReenrollmentBatchStatus(this.wire);

  /// Un statut inconnu vaut refus : une ligne ne reste jamais « en
  /// attente » sur une réponse qu'on ne sait pas lire (elle se repropose).
  static ReenrollmentBatchStatus fromWire(String? value) =>
      values.firstWhere((s) => s.wire == value, orElse: () => rejected);

  /// L'élève est réinscrit (ou l'était déjà) : la ligne ne se repropose pas.
  bool get settledEnrolled => this == applied || this == alreadyEnrolled;
}

/// Une ligne de lot : un élève réinscrit dans un niveau de l'année cible.
class ReenrollmentBatchLine extends Equatable {
  /// uuid5(élève, "reenrollment:" + année cible), cf. `ReenrollmentIds`.
  final String enrollmentId;
  final String studentId;
  final String academicYearId;
  final String schoolLevelGroupId;
  final String schoolLevelId;

  /// `yyyy-MM-dd`.
  final String enrollmentDate;
  final ReenrollmentBatchStatus status;

  /// Code de refus (`ADJOURNED`, `STUDENT_DEACTIVATED`…), si refusée.
  final String? code;

  const ReenrollmentBatchLine({
    required this.enrollmentId,
    required this.studentId,
    required this.academicYearId,
    required this.schoolLevelGroupId,
    required this.schoolLevelId,
    required this.enrollmentDate,
    this.status = ReenrollmentBatchStatus.pending,
    this.code,
  });

  /// [recordedAt] : l'instant où la tablette confirme le lot (ISO-8601 UTC),
  /// l'heure de guichet de chaque ligne (TDB v2, contrat §1).
  Map<String, Object?> toWire({required String recordedAt}) => {
    'enrollmentId': enrollmentId,
    'studentId': studentId,
    'schoolLevelGroupId': schoolLevelGroupId,
    'schoolLevelId': schoolLevelId,
    'enrollmentDate': enrollmentDate,
    'reductionCodes': const <String>[],
    'recordedAt': recordedAt,
  };

  @override
  List<Object?> get props => [
    enrollmentId,
    studentId,
    academicYearId,
    schoolLevelGroupId,
    schoolLevelId,
    enrollmentDate,
    status,
    code,
  ];
}

/// Le résultat du serveur pour une ligne.
class ReenrollmentBatchResult {
  final String enrollmentId;
  final ReenrollmentBatchStatus status;
  final String? code;
  final String? existingEnrollmentId;

  const ReenrollmentBatchResult({
    required this.enrollmentId,
    required this.status,
    this.code,
    this.existingEnrollmentId,
  });

  factory ReenrollmentBatchResult.fromJson(Map<String, dynamic> j) =>
      ReenrollmentBatchResult(
        enrollmentId: j['enrollmentId'] as String,
        status: ReenrollmentBatchStatus.fromWire(j['status'] as String?),
        code: j['code'] as String?,
        existingEnrollmentId: j['existingEnrollmentId'] as String?,
      );
}
