import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_cache_dao.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_wire.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_repository.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

/// Le fil devient entités **ici** (règle 3) ; une réponse illisible est un
/// échec, jamais un tableau à zéro.
class ExpenseOverviewRepositoryImpl implements ExpenseOverviewRepository {
  final Dio _dio;
  final Map<String, dynamic> _extras;
  final ExpenseOverviewCacheDao _cache;
  final CurrentUserContext _currentUser;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  ExpenseOverviewRepositoryImpl({
    required Dio dio,
    required Map<String, dynamic> extras,
    required ExpenseOverviewCacheDao cache,
    required CurrentUserContext currentUser,
    required ConnectivityService connectivity,
    DateTime Function() now = DateTime.now,
  }) : _dio = dio,
       _extras = extras,
       _cache = cache,
       _currentUser = currentUser,
       _connectivity = connectivity,
       _now = now;

  static const _oneYear = 366;
  static const _unreadable = ServerFailure('Tableau de bord illisible.');

  /// La question telle que le serveur la lit. Le jour, la semaine et le mois
  /// portent leur ancre : une photo d'hier ne répond pas pour aujourd'hui.
  static Map<String, dynamic> queryOf(
    ExpenseRegisterPeriod period,
    DateTime today,
  ) {
    final range = period.rangeOf(today: today, yearStart: null);
    return switch (period.scope) {
      ExpenseRegisterScope.today => {
        'period': 'day',
        'date': ExpenseDay.format(today),
      },
      ExpenseRegisterScope.week => {
        'period': 'week',
        'week': ExpenseStatsWindow.isoWeekOf(today),
      },
      ExpenseRegisterScope.month => {
        'period': 'month',
        'month': ExpenseDay.format(today).substring(0, 7),
      },
      ExpenseRegisterScope.custom when range != null => {
        'period': 'custom',
        'from': ExpenseDay.format(range.from),
        'to': ExpenseDay.format(range.to),
      },
      _ => {'period': 'year'},
    };
  }

  @override
  Future<Either<Failure, ExpenseOverview>> overview(
    ExpenseRegisterPeriod period, {
    required DateTime today,
  }) async {
    final query = queryOf(period, today);
    final schoolId = _currentUser.schoolId ?? '';
    // Au compte aussi : une photo avec les salaires ne doit pas s'ouvrir
    // pour quelqu'un qui n'a pas le droit de les lire.
    final key = jsonEncode({'who': _currentUser.ownerKey, ...query});

    Future<Either<Failure, ExpenseOverview>> photo(Failure failure) async {
      try {
        final payload = await _cache.read(schoolId: schoolId, questionKey: key);
        if (payload == null) return Left(failure);
        final value = ExpenseOverviewWire.overview(payload);
        // « Cette année » n'est pas ancrée : passé la rentrée, la photo de
        // l'an dernier ne répond plus.
        if (today.difference(value.context.periodStart).inDays > _oneYear) {
          return Left(failure);
        }
        return Right(value.cached());
      } catch (_) {
        return Left(failure);
      }
    }

    // Pré-garde, pas verdict : la radio « up » ne prouve pas la joignabilité.
    if (!await _connectivity.isOnline()) {
      return photo(const NetworkFailure('Aucune connexion.'));
    }
    final Map<String, dynamic> json;
    final ExpenseOverview value;
    try {
      final response = await _dio.get<Object?>(
        AppConstants.expenseOverviewEndpoint,
        queryParameters: query,
        options: Options(extra: _extras),
      );
      final body = response.data;
      if (body is! Map<String, dynamic>) return const Left(_unreadable);
      json = body;
      value = ExpenseOverviewWire.overview(json);
    } on DioException catch (e) {
      if (e.error is NetworkFailure) return photo(e.error! as NetworkFailure);
      if (e.error is Failure) return Left(e.error! as Failure);
      if (e.response == null) {
        return photo(const NetworkFailure('Network error occurred'));
      }
      return guardOnline<ExpenseOverview>(() => Future.error(e));
    } catch (_) {
      return const Left(_unreadable);
    }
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
    return Right(value);
  }
}
