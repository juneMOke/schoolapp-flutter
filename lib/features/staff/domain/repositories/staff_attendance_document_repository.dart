import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/keyset_pull_runner.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';

/// La pièce jointe d'une justification. Une seule vit par pointage.
abstract class StaffAttendanceDocumentRepository {
  /// La pièce du pointage [attendanceId], ou `null`. Une justification
  /// retirée emporte sa pièce : elle n'est plus rendue.
  Future<Either<Failure, StaffAttendanceDocument?>> of(String attendanceId);

  /// Joint [document] au pointage [record], à la place de la précédente.
  Future<Either<Failure, Unit>> attach(
    StaffAttendanceRecord record,
    CapturedDocument document,
  );

  /// Dépose de nouveau, sous un nouvel identifiant, une pièce refusée ou
  /// retirée par un autre poste.
  Future<Either<Failure, Unit>> resend(
    StaffAttendanceRecord record,
    StaffAttendanceDocument document,
  );

  /// Retire la pièce du pointage [attendanceId].
  Future<Either<Failure, Unit>> remove(String attendanceId);

  /// Les octets, pour les montrer : la copie du poste, sinon le serveur.
  Future<Either<Failure, StaffDocumentContent>> open(
    StaffAttendanceDocument document,
  );

  /// La descente du flux `hr.staff-attendance-documents`.
  Future<Either<Failure, KeysetPullResult>> sync();
}
