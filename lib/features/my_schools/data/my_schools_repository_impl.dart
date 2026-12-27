import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/my_schools/data/account_cache_dao.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_api.dart';
import 'package:school_app_flutter/features/my_schools/data/my_schools_wire.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools.dart';
import 'package:school_app_flutter/features/my_schools/domain/my_schools_repository.dart';
import 'package:school_app_flutter/features/my_schools/domain/new_school.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';

/// En ligne d'abord, et chaque réponse laisse une copie sur l'appareil. La
/// copie ne sert que si le serveur n'a pas pu être JOINT : une erreur qu'il a
/// rendue se montre, une vieille photo la masquerait.
class MySchoolsRepositoryImpl implements MySchoolsRepository {
  static const String _schoolsKind = 'schools';

  final MySchoolsApi _api;
  final AccountCacheDao _cache;
  final CurrentUserContext _currentUser;
  final ConnectivityService _connectivity;
  final DateTime Function() _now;

  const MySchoolsRepositoryImpl({
    required MySchoolsApi api,
    required AccountCacheDao cache,
    required CurrentUserContext currentUser,
    required ConnectivityService connectivity,
    DateTime Function() now = DateTime.now,
  }) : _api = api,
       _cache = cache,
       _currentUser = currentUser,
       _connectivity = connectivity,
       _now = now;

  @override
  Future<Either<Failure, Dated<MySchools>>> schools() =>
      _load(_schoolsKind, _api.schools, MySchoolsWire.list);

  @override
  Future<Dated<MySchools>?> savedSchools() =>
      _saved(_schoolsKind, MySchoolsWire.list);

  @override
  Future<Either<Failure, Dated<SchoolsDashboard>>> dashboard(
    CollectionPeriod period, {
    String? province,
  }) => _load(
    _dashboardKind(period, province),
    () => _api.dashboard(period, province: province),
    MySchoolsWire.dashboard,
  );

  @override
  Future<Dated<SchoolsDashboard>?> savedDashboard(
    CollectionPeriod period, {
    String? province,
  }) => _saved(_dashboardKind(period, province), MySchoolsWire.dashboard);

  @override
  Future<Either<Failure, Dated<SchoolFigures>>> school(
    String id,
    CollectionPeriod period,
  ) => _load(
    'school:$id:${period.wire}',
    () => _api.school(id, period),
    MySchoolsWire.school,
  );

  @override
  Future<Either<Failure, String>> createSchool(NewSchool school) => guardOnline(
    () async => (await _api.createSchool(school))['id'] as String,
  );

  static String _dashboardKind(CollectionPeriod period, String? province) =>
      ['dashboard', period.wire, ?province?.toLowerCase()].join(':');

  Future<Either<Failure, Dated<T>>> _load<T>(
    String kind,
    Future<Map<String, dynamic>> Function() call,
    T Function(Map<String, dynamic>) read,
  ) async {
    // Le compte qui demande, relevé avant l'attente : la réponse se range sous
    // lui, même si la session a changé entre-temps.
    final userId = _currentUser.uid;
    Future<Either<Failure, Dated<T>>> copyOr(Failure failure) async {
      final copy = await _saved(kind, read);
      return copy == null ? Left(failure) : Right(copy);
    }

    if (!await _connectivity.isOnline()) {
      return copyOr(const NetworkFailure('Aucune connexion.'));
    }
    final answer = await guardOnline(() async {
      final json = await call();
      return (json, read(json));
    });
    return answer.fold(
      (failure) async =>
          failure is NetworkFailure ? await copyOr(failure) : Left(failure),
      (answer) async {
        final (json, value) = answer;
        if (userId != null) {
          try {
            await _cache.write(
              userId: userId,
              kind: kind,
              payload: json,
              savedAt: _now(),
            );
          } catch (_) {
            // La copie est un confort : son échec ne coûte pas l'écran.
          }
        }
        return Right(Dated(value));
      },
    );
  }

  Future<Dated<T>?> _saved<T>(
    String kind,
    T Function(Map<String, dynamic>) read,
  ) async {
    final userId = _currentUser.uid;
    if (userId == null) return null;
    try {
      final copy = await _cache.read(userId: userId, kind: kind);
      if (copy == null) return null;
      return Dated(read(copy.$1), savedAt: copy.$2);
    } catch (_) {
      return null;
    }
  }
}
