import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/school_tablet.dart';

/// `GET /api/v1/finance/devices` et `POST …/{id}/revocation` (contrat S1 §1,
/// permission `finance.device.enroll`).
class SchoolTabletsApi {
  final Dio _dio;

  const SchoolTabletsApi(this._dio);

  Future<List<SchoolTablet>> list() async {
    final response = await _dio.get<List<dynamic>>(
      AppConstants.financeDevicesEndpoint,
    );
    return [
      for (final row in response.data ?? const <dynamic>[])
        SchoolTablet.fromJson(row as Map<String, dynamic>),
    ];
  }

  Future<SchoolTablet> revoke(String id, String reason) async {
    final response = await _dio.post<Map<String, dynamic>>(
      AppConstants.financeDeviceRevocationEndpoint(id),
      data: {'reason': reason},
    );
    return SchoolTablet.fromJson(response.data ?? {'id': id});
  }
}
