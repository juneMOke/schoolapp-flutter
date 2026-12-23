import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';

part 'fin_dashboard_api.g.dart';

/// Les deux lectures JSON du tableau de bord v2. Le corps est rendu tel quel
/// (`dynamic`) : le dépôt le décode en modèles **et** le range comme photo
/// hors ligne.
@RestApi()
abstract class FinDashboardApi {
  factory FinDashboardApi(Dio dio, {String baseUrl}) = _FinDashboardApi;

  @GET(AppConstants.finDashDashboardEndpoint)
  Future<dynamic> dashboard(
    @Extras() Map<String, dynamic> extras,
    @Queries() Map<String, dynamic> query,
  );

  @GET(AppConstants.finDashPaymentsEndpoint)
  Future<dynamic> payments(
    @Extras() Map<String, dynamic> extras,
    @Queries() Map<String, dynamic> query,
  );
}
