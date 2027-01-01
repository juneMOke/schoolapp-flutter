import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/finance/fees_v2/data/online/fee_item_wire.dart';

part 'fee_items_api.g.dart';

/// Écritures du barème (contrat §1.3) : en ligne, jamais rejouées par une
/// outbox (U3). La dernière écriture l'emporte : aucune version n'est exigée.
@RestApi()
abstract class FeeItemsApi {
  factory FeeItemsApi(Dio dio, {String baseUrl}) = _FeeItemsApi;

  /// Les trois écritures rendent `{feeItem, retroactive, archived}` : une
  /// création est rétroactive elle aussi (créances des élèves déjà inscrits).
  @POST(AppConstants.feeItemsEndpoint)
  Future<FeeWriteResultModel> create(
    @Extras() Map<String, dynamic> extras,
    @Body() FeeItemWriteModel body,
  );

  @PUT(AppConstants.feeItemEndpoint)
  Future<FeeWriteResultModel> update(
    @Extras() Map<String, dynamic> extras,
    @Path('id') String id,
    @Body() FeeItemWriteModel body,
  );

  @DELETE(AppConstants.feeItemEndpoint)
  Future<FeeWriteResultModel> delete(
    @Extras() Map<String, dynamic> extras,
    @Path('id') String id,
    @Query('schoolLevelId') String? schoolLevelId,
  );
}
