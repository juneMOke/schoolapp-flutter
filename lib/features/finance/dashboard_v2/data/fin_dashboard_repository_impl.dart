import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/fin_dashboard_export_api.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_journal_models.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/repositories/fin_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';

/// Le fil est lu en entités **ici** (règle 3). Une réponse illisible devient
/// un échec : un tableau à zéro ferait croire que rien n'a été perçu.
///
/// Hors ligne (coupure, ou radio éteinte), la dernière photo de la **même
/// question** revient, datée ; une autre question échoue en réseau plutôt que
/// de montrer des chiffres sous une période qui n'est pas la leur.
class FinDashboardRepositoryImpl implements FinDashboardRepository {
  final FinDashboardApi _api;
  final FinDashboardExportApi _exportApi;
  final FinDashboardCacheDao _cache;
  final CurrentUserContext _currentUser;
  final ConnectivityService _connectivity;
  final Map<String, dynamic> _extras;
  final DateTime Function() _now;

  FinDashboardRepositoryImpl({
    required FinDashboardApi api,
    required FinDashboardExportApi exportApi,
    required FinDashboardCacheDao cache,
    required CurrentUserContext currentUser,
    required ConnectivityService connectivity,
    required Map<String, dynamic> extras,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _exportApi = exportApi,
       _cache = cache,
       _currentUser = currentUser,
       _connectivity = connectivity,
       _extras = extras,
       _now = now;

  String get _schoolId => _currentUser.schoolId ?? '';

  @override
  Future<Either<Failure, FinDashboard>> dashboard(
    String academicYearId,
    FinDashWindow window,
  ) => _read(
    academicYearId: academicYearId,
    kind: FinDashCacheKind.dashboard,
    query: window.toQuery(),
    fetch: (q) => _api.dashboard(_extras, q),
    decode: (json) => FinDashboardModel.fromJson(json).toEntity(),
    cached: (value, _) => value.cached(),
  );

  @override
  Future<Either<Failure, FinJournalPage>> journal(
    String academicYearId,
    FinDashWindow window,
    FinJournalFilter filter, {
    required int page,
    required int size,
  }) => _read(
    academicYearId: academicYearId,
    kind: FinDashCacheKind.journal,
    query: {
      ...window.toQuery(),
      ...filter.toQuery(),
      'page': page,
      'size': size,
    },
    fetch: (q) => _api.payments(_extras, q),
    decode: (json) => FinJournalPageModel.fromJson(json).toEntity(),
    cached: (value, at) => value.cached(at),
  );

  @override
  Future<Either<Failure, CashReportFile>> export(
    FinDashWindow window,
    FinJournalFilter filter,
    CashReportFormat format,
  ) => guardOnline(
    () => _exportApi.export({...window.toQuery(), ...filter.toQuery()}, format),
  );

  Future<Either<Failure, T>> _read<T>({
    required String academicYearId,
    required FinDashCacheKind kind,
    required Map<String, dynamic> query,
    required Future<dynamic> Function(Map<String, dynamic>) fetch,
    required T Function(Map<String, dynamic>) decode,
    required T Function(T value, DateTime at) cached,
  }) async {
    Future<Either<Failure, T>> offline(Failure f) async {
      try {
        final photo = await _cache.read(
          schoolId: _schoolId,
          academicYearId: academicYearId,
          kind: kind,
        );
        if (photo == null || _key(photo.query) != _key(query)) return Left(f);
        return Right(cached(decode(photo.payload), photo.fetchedAt));
      } catch (_) {
        return Left(f);
      }
    }

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) {
      return offline(const NetworkFailure('Aucune connexion.'));
    }
    final Map<String, dynamic> json;
    final T value;
    try {
      final body = await fetch(query);
      if (body is! Map<String, dynamic>) {
        return const Left(ServerFailure('Réponse des finances illisible.'));
      }
      json = body;
      value = decode(json);
    } on DioException catch (e) {
      if (e.error is NetworkFailure) return offline(e.error as NetworkFailure);
      if (e.error is Failure) return Left(e.error as Failure);
      if (e.response == null) {
        return offline(const NetworkFailure('Network error occurred'));
      }
      return guardOnline<T>(() => Future.error(e));
    } catch (_) {
      return const Left(ServerFailure('Réponse des finances illisible.'));
    }
    try {
      await _cache.write(
        schoolId: _schoolId,
        academicYearId: academicYearId,
        kind: kind,
        query: query,
        payload: json,
        fetchedAt: _now(),
      );
    } catch (_) {
      // La photo est un confort : son échec ne coûte pas l'écran.
    }
    return Right(value);
  }

  /// La question, clés triées : `{a, b}` et `{b, a}` sont la même.
  static String _key(Map<String, dynamic> query) {
    final keys = query.keys.toList()..sort();
    return jsonEncode({for (final k in keys) k: '${query[k]}'});
  }
}
