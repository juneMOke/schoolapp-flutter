import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';

/// `POST /api/v1/finance/devices` (contrat S1 §1). Réponse 201, ou 200 au
/// rejeu du même id avec la même clé : `{id, code, label, enrolledAt,
/// revokedAt}`.
class TabletEnrollmentApi {
  final Dio _dio;

  const TabletEnrollmentApi(this._dio);

  Future<TabletEnrollment> enroll({
    required String deviceId,
    required String label,
    required String publicKey,
    required int generation,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.financeDevicesEndpoint,
      data: {'id': deviceId, 'label': label, 'publicKey': publicKey},
    );
    final body = response.data ?? const <String, dynamic>{};
    return TabletEnrollment(
      deviceId: (body['id'] as String?) ?? deviceId,
      code: body['code'] as String,
      label: (body['label'] as String?) ?? label,
      generation: generation,
      enrolledAt: DateTime.tryParse((body['enrolledAt'] as String?) ?? ''),
      revokedAt: DateTime.tryParse((body['revokedAt'] as String?) ?? ''),
    );
  }
}
