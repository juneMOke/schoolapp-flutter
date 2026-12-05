import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

/// `GET /expense-stats/dashboard`, en Dio direct (patron des Frais scolaires) :
/// aucune génération pour une route en lecture seule.
class ExpenseStatsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const ExpenseStatsApi(this._dio, this._extras);

  Future<Object?> dashboard(Map<String, dynamic> query) async {
    final response = await _dio.get<Object?>(
      AppConstants.expenseDashboardEndpoint,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    return response.data;
  }
}
