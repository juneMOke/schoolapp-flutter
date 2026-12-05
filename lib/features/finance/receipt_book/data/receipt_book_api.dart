import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_range.dart';

/// Les routes du carnet (contrat S1 §2), en ligne.
class ReceiptBookApi {
  final Dio _dio;

  const ReceiptBookApi(this._dio);

  /// Réserve 200 numéros ; le rejeu du même [requestId] rend la même plage.
  Future<ReceiptRange> reserve({
    required String requestId,
    required String deviceId,
    required String academicYearId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.receiptRangesEndpoint,
      data: {
        'id': requestId,
        'deviceId': deviceId,
        'academicYearId': academicYearId,
      },
    );
    return ReceiptRange.fromJson(response.data!);
  }

  /// Les plages OUVERTES de la tablette, connues du serveur.
  Future<List<ReceiptRange>> openRanges(String deviceId) async {
    final response = await _dio.get<List<dynamic>>(
      AppConstants.receiptRangesEndpoint,
      queryParameters: {'deviceId': deviceId},
    );
    return [
      for (final raw in response.data ?? const [])
        ReceiptRange.fromJson(raw as Map<String, dynamic>),
    ];
  }

  /// Clôt une plage (`RETURNED`) ; idempotent. Ses numéros jamais servis
  /// deviennent non utilisés, côté serveur.
  Future<void> close(String rangeId) => _dio.post<void>(
    AppConstants.receiptRangeClosureEndpoint.replaceFirst('{rangeId}', rangeId),
  );

  /// Déclare des numéros non utilisés ; rend un statut par numéro
  /// (`VOIDED`, `ALREADY_VOID`, `REJECTED`).
  Future<Map<String, String>> declareVoids({
    required String requestId,
    required String deviceId,
    required Map<String, String> reasonByNumber,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.receiptVoidsEndpoint,
      data: {
        'id': requestId,
        'deviceId': deviceId,
        'numbers': [
          for (final e in reasonByNumber.entries)
            {'number': e.key, 'reason': e.value},
        ],
      },
    );
    return {
      for (final raw in (response.data?['results'] as List?) ?? const [])
        (raw as Map)['number'] as String: raw['status'] as String,
    };
  }
}
