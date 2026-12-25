import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';

/// Résultats ▸ Documents : tout est composé et gardé par le serveur, en ligne
/// seulement.
abstract interface class ResultDocumentsRepository {
  Future<Either<Failure, ResultDocumentPreview>> preview(
    String academicYearId,
    ResultDocumentChoice choice,
  );

  /// Lance la génération [id], fabriqué par l'appareil : la rejouer rend la
  /// même tâche, jamais une seconde.
  Future<Either<Failure, ResultDocument>> generate(
    String academicYearId,
    ResultDocumentChoice choice, {
    required String id,
  });

  Future<Either<Failure, ResultDocument>> document(String id);

  Future<Either<Failure, PrintableDocument>> file(String id, int rank);

  Future<Either<Failure, ResultDocumentsPage>> history(
    String academicYearId,
    ResultDocumentsFilter filter, {
    required int page,
    required int size,
  });
}
