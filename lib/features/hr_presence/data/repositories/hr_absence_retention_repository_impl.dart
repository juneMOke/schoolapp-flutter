import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/hr_presence/data/local/hr_absence_retention_dao.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';

class HrAbsenceRetentionRepositoryImpl implements HrAbsenceRetentionRepository {
  final HrAbsenceRetentionDao _dao;

  const HrAbsenceRetentionRepositoryImpl(this._dao);

  @override
  Future<Either<Failure, Set<String>>> ofMonth(String schoolId, String month) =>
      _guard(() => _dao.ofMonth(schoolId, month));

  @override
  Future<Either<Failure, Unit>> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  }) => _guard(() async {
    await _dao.retain(schoolId, absences, nowMs: nowMs);
    return unit;
  });

  @override
  Future<Either<Failure, Unit>> forget(
    String schoolId,
    String staffMemberId,
    String day,
  ) => _guard(() async {
    await _dao.forget(schoolId, staffMemberId, day);
    return unit;
  });

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() run) async {
    try {
      return Right(await run());
    } catch (e) {
      return Left(StorageFailure(e.toString()));
    }
  }
}
