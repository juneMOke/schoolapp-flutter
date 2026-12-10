import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_documents.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';

/// Résultats ▸ Résultats par classe, calculé par le serveur. La page seule a
/// une copie datée hors ligne ; la fiche et les documents demandent le réseau.
abstract class ClassResultsRepository {
  /// [cibleKey] `null` : la cible par défaut du serveur (C4).
  Future<Either<Failure, ClassResults>> classResults({
    required String academicYearId,
    required String classroomId,
    String? cibleKey,
  });

  Future<Either<Failure, ClassResultsSheet>> sheet({
    required String classroomId,
    required String studentId,
    String? cibleKey,
  });

  Future<Either<Failure, PrintableDocument>> rankingPdf({
    required String classroomId,
    required String cibleKey,
  });

  Future<Either<Failure, ClassResultsSpreadsheet>> rankingXlsx({
    required String classroomId,
    required String cibleKey,
  });

  Future<Either<Failure, ClassResultsBulletin>> bulletin({
    required String classroomId,
    required String studentId,
    required String cibleKey,
  });

  Future<Either<Failure, PrintableDocument>> evolutionPdf({
    required String classroomId,
    required String studentId,
  });
}
