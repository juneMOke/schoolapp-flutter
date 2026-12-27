import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/repositories/staff_attendance_document_repository.dart';

/// La pièce jointe d'un pointage justifié, s'il y en a une.
class LoadStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const LoadStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, StaffAttendanceDocument?>> call(String attendanceId) =>
      _repository.of(attendanceId);
}

/// Joint une pièce, à la place de la précédente.
class AttachStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const AttachStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    StaffAttendanceRecord record,
    CapturedDocument document,
  ) => _repository.attach(record, document);
}

/// Dépose de nouveau une pièce refusée, ou retirée par un autre poste.
class ResendStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const ResendStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    StaffAttendanceRecord record,
    StaffAttendanceDocument document,
  ) => _repository.resend(record, document);
}

/// Retire la pièce d'un pointage.
class RemoveStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const RemoveStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(String attendanceId) =>
      _repository.remove(attendanceId);
}

/// Les octets d'une pièce jointe, pour la montrer.
class OpenStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const OpenStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, StaffDocumentContent>> call(
    StaffAttendanceDocument document,
  ) => _repository.open(document);
}

/// Garde la pièce d'un pointage pendant que son geste peut s'annuler.
class HoldStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const HoldStaffAttendanceDocumentUseCase(this._repository);

  Future<HeldStaffAttendanceDocument?> call(String attendanceId) =>
      _repository.hold(attendanceId);
}

/// « Annuler » : la pièce gardée est jointe de nouveau, après le motif remis.
class RestoreStaffAttendanceDocumentUseCase {
  final StaffAttendanceDocumentRepository _repository;

  const RestoreStaffAttendanceDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(
    StaffAttendanceRecord record,
    HeldStaffAttendanceDocument held,
  ) => _repository.restore(record, held);
}
