import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

/// Les routes de « Mes écoles ». Elles ne travaillent dans aucune école : le
/// serveur y répond même si celle du jeton vient d'être retirée au compte.
class MySchoolsApi {
  final Dio _dio;
  final Map<String, dynamic> _extras;

  const MySchoolsApi(this._dio, this._extras);

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? query,
  ]) async {
    final response = await _dio.get<Object?>(
      path,
      queryParameters: query,
      options: Options(extra: _extras),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw FormatException('Réponse illisible : $path');
    }
    return body;
  }

  Future<Map<String, dynamic>> schools() =>
      _get(AppConstants.mySchoolsEndpoint);

  Future<Map<String, dynamic>> dashboard(
    CollectionPeriod period, {
    String? province,
  }) => _get(AppConstants.mySchoolsDashboardEndpoint, {
    'period': period.wire,
    'province': ?province,
  });

  /// 404 si l'école n'est pas une des siennes.
  Future<Map<String, dynamic>> school(String id, CollectionPeriod period) =>
      _get('${AppConstants.mySchoolsEndpoint}/$id', {'period': period.wire});

  Future<Map<String, dynamic>> createSchool(NewSchool school) async {
    final response = await _dio.post<Object?>(
      AppConstants.schoolsEndpoint,
      data: {
        'school': {
          'name': school.name,
          'country': school.country,
          'city': school.city,
          'district': school.district,
          'municipality': school.municipality,
          'address': school.address,
          'phone': school.phone,
          'email': school.email,
        },
        'administrator': {
          'firstName': school.headFirstName,
          'lastName': school.headLastName,
          'email': school.headEmail,
          'password': school.headPassword,
        },
      },
      options: Options(extra: _extras),
    );
    final body = response.data;
    if (body is! Map<String, dynamic>) {
      throw const FormatException('Réponse illisible : création d\'école');
    }
    return body;
  }
}
