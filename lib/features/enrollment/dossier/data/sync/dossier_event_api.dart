import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_dto.dart';

/// La descente du journal du dossier (contrat §2.4).
class DossierEventApi {
  final Dio _dio;

  const DossierEventApi(this._dio);

  /// Une page du flux. `academicYearId` absent : l'année active du serveur,
  /// comme `/sync/enrollments`. Un 304 remonte en `DioException`, comme le
  /// lit `KeysetPullRunner`.
  Future<DossierEventPageDto> pull(
    Map<String, dynamic> extras,
    String? cursor,
    int limit, {
    String? academicYearId,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncEnrollmentDossierEventsEndpoint,
      queryParameters: {
        'academicYearId': ?academicYearId,
        'cursor': ?cursor,
        'limit': limit,
      },
      options: Options(extra: extras),
    );
    return DossierEventPageDto.fromJson(response.data ?? const {});
  }
}
