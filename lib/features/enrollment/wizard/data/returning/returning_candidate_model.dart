import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';

/// `ReturningCandidate` du swagger, lu à la main (pas de génération).
class ReturningCandidateModel {
  final Map<String, dynamic> json;

  const ReturningCandidateModel(this.json);

  factory ReturningCandidateModel.fromJson(Map<String, dynamic> json) =>
      ReturningCandidateModel(json);

  /// `null` quand la fiche est illisible ou sa voie inconnue : une fiche
  /// qu'on ne sait pas rattacher ne s'affiche pas.
  ReturningCandidate? toEntity() {
    final path = ReturnPath.fromWire(json['returnPath'] as String?);
    final d = json['deactivation'];
    final studentId = json['studentId'];
    if (path == null || d is! Map<String, dynamic> || studentId is! String) {
      return null;
    }
    final enrollmentId = d['enrollmentId'];
    final yearId = d['academicYearId'];
    final at = d['suspendedAt'];
    if (enrollmentId is! String || yearId is! String || at is! String) {
      return null;
    }
    return ReturningCandidate(
      studentId: studentId,
      matriculationNumber: json['matriculationNumber'] as String?,
      lastName: json['lastName'] as String? ?? '',
      surname: json['surname'] as String? ?? '',
      firstName: json['firstName'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      gender: json['gender'] as String?,
      path: path,
      deactivation: ReturningDeactivation(
        enrollmentId: enrollmentId,
        academicYearId: yearId,
        academicYearName: d['academicYearName'] as String?,
        suspendedAt: at,
        reason: d['reason'] as String?,
        precision: d['precision'] as String?,
        classroomName: d['classroomName'] as String?,
      ),
    );
  }
}
