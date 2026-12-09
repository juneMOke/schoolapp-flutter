import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_dto.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_gestures.dart';

/// Les quatre échanges du suivi : deux lots de gestes, deux flux.
///
/// **Un geste par lot** : chaque geste a son entrée d'outbox, et un refus ne
/// touche que le sien.
class RecoveryFollowUpApi {
  final Dio _dio;

  const RecoveryFollowUpApi(this._dio);

  Future<FollowUpGestureResult> pushMark(
    Map<String, dynamic> extras,
    RecoveryMarkGesture gesture,
  ) async {
    final response = await _dio.post<Object?>(
      AppConstants.syncRecoveryMarksEndpoint,
      data: {
        'lines': [gesture.toLine()],
      },
      options: Options(extra: extras),
    );
    return FollowUpGestureResult.parseFirst(response.data, 'markId');
  }

  Future<FollowUpGestureResult> pushPromise(
    Map<String, dynamic> extras,
    PaymentPromiseGesture gesture,
  ) async {
    final response = await _dio.post<Object?>(
      AppConstants.syncPaymentPromisesEndpoint,
      data: {
        'lines': [gesture.toLine()],
      },
      options: Options(extra: extras),
    );
    return FollowUpGestureResult.parseFirst(response.data, 'id');
  }

  /// Une page du flux des marques de [academicYearId]. Un 304 remonte en
  /// `DioException`, comme le lit `KeysetPullRunner`.
  Future<RecoveryMarkPageDto> pullMarks(
    Map<String, dynamic> extras, {
    required String academicYearId,
    String? cursor,
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncRecoveryMarksEndpoint,
      queryParameters: {
        'academicYearId': academicYearId,
        'cursor': ?cursor,
        'limit': limit,
      },
      options: Options(extra: extras),
    );
    return RecoveryMarkPageDto.fromJson(response.data ?? const {});
  }

  Future<PaymentPromisePageDto> pullPromises(
    Map<String, dynamic> extras, {
    required String academicYearId,
    String? cursor,
    required int limit,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      AppConstants.syncPaymentPromisesEndpoint,
      queryParameters: {
        'academicYearId': academicYearId,
        'cursor': ?cursor,
        'limit': limit,
      },
      options: Options(extra: extras),
    );
    return PaymentPromisePageDto.fromJson(response.data ?? const {});
  }
}
