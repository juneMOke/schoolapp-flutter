import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_documents_api.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_export_params.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_documents_repository.dart';

class FirstEnrollmentDocumentsRepositoryImpl
    implements FirstEnrollmentDocumentsRepository {
  static const _notPrintable = 'ENROLLMENTS_NOT_PRINTABLE';

  final FirstEnrollmentDocumentsApi _api;

  const FirstEnrollmentDocumentsRepositoryImpl(this._api);

  @override
  Future<Either<Failure, PrintableDocument>> listExport(
    FirstEnrollmentQuery query, {
    required bool pdf,
  }) => guardOnline(
    () => _api.list(FirstEnrollmentExportParams.of(query), pdf: pdf),
  );

  @override
  Future<Either<Failure, PrintableDocument>> selectionExport(
    List<String> enrollmentIds,
    FirstEnrollmentSort sort,
  ) => guardOnline(() => _api.selectionXlsx(enrollmentIds, sort.name));

  @override
  Future<Either<Failure, PrintableDocument>> sheets(
    List<String> enrollmentIds,
  ) async {
    final result = await guardOnline(() => _api.sheets(enrollmentIds));
    return result.leftMap(_refusal);
  }

  /// Le 422 du lot devient un refus nommé ; ses ids se lisent sans schéma,
  /// une forme inattendue retombe sur l'échec d'origine.
  static Failure _refusal(Failure failure) {
    if (failure is! ApiValidationFailure ||
        failure.detailCode != _notPrintable) {
      return failure;
    }
    final refused = failure.details?['refused'];
    if (refused is! List) return failure;
    final ids = [
      for (final r in refused)
        if (r is Map && r['enrollmentId'] is String)
          r['enrollmentId'] as String,
    ];
    return ids.isEmpty ? failure : EnrollmentSheetsRefusedFailure(ids);
  }
}
