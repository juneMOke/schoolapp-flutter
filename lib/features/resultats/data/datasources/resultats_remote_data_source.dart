import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';

part 'resultats_remote_data_source.g.dart';

/// Les grandes périodes d'une classe — authentifié (JWT).
///
/// Le marqueur d'authentification est transmis via [Extras] (comme
/// `getMyCourses`) ; la base URL est gérée par `DioClient` (jamais hardcodée).
@RestApi()
abstract class ResultatsRemoteDataSource {
  factory ResultatsRemoteDataSource(Dio dio, {String baseUrl}) =
      _ResultatsRemoteDataSource;

  /// Grandes périodes d'une classe (source des `periodeScolaireId`), avec la
  /// période courante marquée. Scopé classe : un seul query param `classroomId`.
  @GET(AppConstants.resultatsPeriodesEndpoint)
  Future<List<PeriodeScolaireModel>> getPeriodesScolaires(
    @Extras() Map<String, dynamic> extras,
    @Query('classroomId') String classroomId,
  );
}
