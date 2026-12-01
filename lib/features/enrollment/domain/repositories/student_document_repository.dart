import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';

/// Pièces jointes du dossier d'un élève (R10) : écrites hors ligne, envoyées
/// après le dossier, sans jamais bloquer l'inscription.
abstract class StudentDocumentRepository {
  /// Pièces vivantes de [studentId], les plus récentes en tête.
  Future<Either<Failure, List<StudentDocument>>> documentsOf(String studentId);

  /// Scelle [document] et le met en file. [academicYearId] : l'année du
  /// dossier, dont l'envoi attend l'accusé.
  Future<Either<Failure, Unit>> add({
    required String studentId,
    required String? academicYearId,
    required StudentDocumentKind kind,
    ReportCardLevel? level,
    required CapturedDocument document,
  });

  /// Les classes dont on demande le bulletin, sous [targetLevelId].
  Future<List<ReportCardLevel>> reportCardLevelsBelow(String? targetLevelId);

  /// Retire une pièce : effacée sur place si elle n'est pas encore partie,
  /// sinon retrait mis en file.
  Future<Either<Failure, Unit>> remove(StudentDocument document);

  /// Les octets d'une pièce (vignette), lus sur l'appareil ; `null` sinon.
  Future<Uint8List?> bytesOf(String documentId);
}
