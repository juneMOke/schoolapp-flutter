import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidate_model.dart';

part 'returning_candidates_api.g.dart';

/// R5 : `GET /api/v1/students/returning-candidates` (`enrollment.read`).
@RestApi()
abstract class ReturningCandidatesApi {
  factory ReturningCandidatesApi(Dio dio, {String baseUrl}) =
      _ReturningCandidatesApi;

  @GET(AppConstants.returningCandidatesEndpoint)
  Future<List<ReturningCandidateModel>> find(
    @Extras() Map<String, dynamic> extras,
    @Query('lastName') String lastName,
    @Query('surname') String surname,
    @Query('firstName') String? firstName,
  );
}
