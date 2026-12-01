import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/student_document_repository.dart';

class LoadStudentDocumentsUseCase {
  final StudentDocumentRepository _repository;

  const LoadStudentDocumentsUseCase(this._repository);

  Future<Either<Failure, List<StudentDocument>>> call(String studentId) =>
      _repository.documentsOf(studentId);
}

class AddStudentDocumentUseCase {
  final StudentDocumentRepository _repository;

  const AddStudentDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call({
    required String studentId,
    required String? academicYearId,
    required StudentDocumentKind kind,
    ReportCardLevel? level,
    required CapturedDocument document,
  }) => _repository.add(
    studentId: studentId,
    academicYearId: academicYearId,
    kind: kind,
    level: level,
    document: document,
  );
}

class LoadReportCardLevelsUseCase {
  final StudentDocumentRepository _repository;

  const LoadReportCardLevelsUseCase(this._repository);

  Future<List<ReportCardLevel>> call(String? targetLevelId) =>
      _repository.reportCardLevelsBelow(targetLevelId);
}

class RemoveStudentDocumentUseCase {
  final StudentDocumentRepository _repository;

  const RemoveStudentDocumentUseCase(this._repository);

  Future<Either<Failure, Unit>> call(StudentDocument document) =>
      _repository.remove(document);
}

class ReadStudentDocumentBytesUseCase {
  final StudentDocumentRepository _repository;

  const ReadStudentDocumentBytesUseCase(this._repository);

  Future<Uint8List?> call(String documentId) => _repository.bytesOf(documentId);
}
