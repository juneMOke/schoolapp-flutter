import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_dto.dart';

/// Les deux échanges des mouvements de classe : envoyer un geste, tirer
/// l'historique de l'année.
class ClassroomMovementApi {
  final Dio _dio;

  const ClassroomMovementApi(this._dio);

  Future<MovementAck> push(
    Map<String, dynamic> extras,
    Map<String, Object?> body,
  ) async {
    final response = await _dio.post<Object?>(
      AppConstants.syncClassroomMovementsEndpoint,
      data: body,
      options: Options(extra: extras),
    );
    return MovementAck.parse(response.data);
  }

  Future<MovementPageDto> pull(
    Map<String, dynamic> extras, {
    required String academicYearId,
    required int limit,
    String? cursor,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncClassroomMovementsEndpoint,
      queryParameters: {
        'academicYearId': academicYearId,
        'cursor': ?cursor,
        'limit': limit,
      },
      options: Options(extra: extras),
    );
    return MovementPageDto.fromJson(response.data ?? const {});
  }
}
