import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';

/// Le lot de fiches refusé en bloc (422 `ENROLLMENTS_NOT_PRINTABLE`) : rien
/// n'a été émis ; [enrollmentIds] dit lesquels ont fait refuser le lot.
class EnrollmentSheetsRefusedFailure extends Failure {
  final List<String> enrollmentIds;

  const EnrollmentSheetsRefusedFailure(this.enrollmentIds)
    : super('Enrollment sheets refused');

  @override
  List<Object?> get props => [message, enrollmentIds];
}

/// Les documents composés par le serveur (contrat §3-§4) : en ligne seulement.
abstract class FirstEnrollmentDocumentsRepository {
  /// Toute la liste sur [query] (liste, motif, critères, tri), sans
  /// pagination. Jamais sur la liste « Brouillons ».
  Future<Either<Failure, PrintableDocument>> listExport(
    FirstEnrollmentQuery query, {
    required bool pdf,
  });

  /// L'Excel des élèves cochés, dans l'ordre du tri.
  Future<Either<Failure, PrintableDocument>> selectionExport(
    List<String> enrollmentIds,
    FirstEnrollmentSort sort,
  );

  /// Les fiches d'inscription, un seul PDF ; un refus du lot rend
  /// [EnrollmentSheetsRefusedFailure].
  Future<Either<Failure, PrintableDocument>> sheets(List<String> enrollmentIds);
}
