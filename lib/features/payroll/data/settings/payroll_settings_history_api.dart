import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

part 'payroll_settings_history_api.g.dart';

/// L'historique du barème (contrat Paie v2, §6) — lecture seule, en ligne. Le
/// corps se lit brut : une valeur d'avant ou d'après est de n'importe quel
/// type.
@RestApi()
abstract class PayrollSettingsHistoryApi {
  factory PayrollSettingsHistoryApi(Dio dio, {String baseUrl}) =
      _PayrollSettingsHistoryApi;

  @GET(AppConstants.payrollSettingsVersionsEndpoint)
  Future<dynamic> versions(@Extras() Map<String, dynamic> extras);
}
