import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_api.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/payroll/data/dashboard/payroll_dashboard_json.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_dashboard_repository.dart';

/// Le tableau de bord de la paie : le serveur (règle n° 14) et, sans réseau,
/// sa dernière réponse à la même question. Un refus ou une panne du serveur
/// restent des erreurs : aucune photo ne les masque.
class PayrollDashboardRepositoryImpl implements PayrollDashboardRepository {
  final PayrollDashboardApi _api;
  final ConnectivityService _connectivity;
  final Map<String, dynamic> _requiredAuth;
  final PayrollDashboardCacheDao _cache;
  final CurrentUserContext _currentUser;
  final DateTime Function() _now;

  const PayrollDashboardRepositoryImpl({
    required PayrollDashboardApi api,
    required ConnectivityService connectivity,
    required Map<String, dynamic> requiredAuth,
    required PayrollDashboardCacheDao cache,
    required CurrentUserContext currentUser,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _connectivity = connectivity,
       _requiredAuth = requiredAuth,
       _cache = cache,
       _currentUser = currentUser,
       _now = now;

  @override
  Future<Either<Failure, PayrollDashboard>> read(
    String month, {
    PayrollDashboardFilter filter = PayrollDashboardFilter.all,
    String? query,
  }) async {
    final trimmed = query?.trim();
    final search = trimmed == null || trimmed.isEmpty ? null : trimmed;
    // L'école et le compte sont ceux qui posent la question : une bascule
    // pendant la réponse ne range pas la photo chez l'autre.
    final schoolId = _currentUser.schoolId ?? '';
    final key = jsonEncode({
      'who': _currentUser.ownerKey,
      'month': month,
      'filter': filter.wire,
    });
    Future<Either<Failure, PayrollDashboard>> photo(Failure failure) =>
        search != null
        ? Future.value(Left(failure))
        : _photo(failure, schoolId: schoolId, key: key);

    if (!await _connectivity.isOnline()) {
      return photo(const NetworkFailure('Aucune connexion.'));
    }
    final Map<String, dynamic> json;
    final PayrollDashboard dashboard;
    try {
      json =
          await _api.dashboard(_requiredAuth, month, filter.wire, search)
              as Map<String, dynamic>;
      dashboard = PayrollDashboardJson.fromJson(json);
    } on DioException catch (e) {
      if (e.error is NetworkFailure) return photo(e.error! as NetworkFailure);
      if (e.error is Failure) return Left(e.error! as Failure);
      return e.response == null
          ? photo(const NetworkFailure('Network error occurred'))
          : const Left(ServerFailure('Unexpected response'));
    } catch (_) {
      // Une réponse illisible est une erreur, pas un tableau de bord vide.
      return const Left(ServerFailure('Unexpected error occurred'));
    }
    if (search == null && schoolId.isNotEmpty) {
      try {
        await _cache.write(
          schoolId: schoolId,
          questionKey: key,
          payload: json,
          fetchedAt: _now(),
        );
      } catch (_) {
        // La photo est un confort : son échec ne coûte pas l'écran.
      }
    }
    return Right(dashboard);
  }

  Future<Either<Failure, PayrollDashboard>> _photo(
    Failure failure, {
    required String schoolId,
    required String key,
  }) async {
    try {
      final payload = await _cache.read(schoolId: schoolId, questionKey: key);
      return payload == null
          ? Left(failure)
          : Right(PayrollDashboardJson.fromJson(payload).cached());
    } catch (_) {
      return Left(failure);
    }
  }
}
