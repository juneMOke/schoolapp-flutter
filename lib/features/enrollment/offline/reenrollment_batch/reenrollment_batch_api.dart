import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';

/// `POST /api/v1/sync/reenrollments` : un lot, un résultat par ligne, dans
/// l'ordre (contrat Inscriptions v1).
class ReenrollmentBatchApi {
  final Dio _dio;

  const ReenrollmentBatchApi(this._dio);

  Future<List<ReenrollmentBatchResult>> push(
    Map<String, dynamic> extras,
    Map<String, dynamic> payload,
  ) async {
    final response = await _dio.post<Object?>(
      AppConstants.syncReenrollmentsEndpoint,
      data: {
        'targetAcademicYearId': payload['targetAcademicYearId'],
        'lines': payload['lines'],
        if (payload['authorId'] != null)
          kOutboxAuthorIdKey: payload['authorId'],
      },
      // Une attestation scellée par ligne : bien plus long qu'un JSON de
      // guichet.
      options: Options(
        extra: extras,
        receiveTimeout: AppConstants.recouvrementRelanceListTimeout,
      ),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Réponse du lot illisible');
    }
    return [
      for (final raw in (body['results'] as List<dynamic>? ?? const []))
        if (raw is Map<String, dynamic>) ReenrollmentBatchResult.fromJson(raw),
    ];
  }
}
