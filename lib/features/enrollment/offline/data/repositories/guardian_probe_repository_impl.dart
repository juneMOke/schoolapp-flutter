import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/guardian_probe_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/guardian_probe_repository.dart';

class GuardianProbeRepositoryImpl implements GuardianProbeRepository {
  final GuardianProbeDao _dao;

  const GuardianProbeRepositoryImpl(this._dao);

  @override
  Future<Either<Failure, LocalParent?>> ownerOfPhone(
    String phone, {
    String? excludedParentId,
  }) => _guard(() => _dao.ownerOfPhone(phone, excludedId: excludedParentId));

  @override
  Future<Either<Failure, LocalParent?>> homonymOf({
    required String lastName,
    required String surname,
    required String firstName,
    String? excludedParentId,
  }) => _guard(
    () => _dao.homonymOf(
      lastName: lastName,
      surname: surname,
      firstName: firstName,
      excludedId: excludedParentId,
    ),
  );

  Future<Either<Failure, LocalParent?>> _guard(
    Future<LocalParent?> Function() read,
  ) async {
    try {
      return Right(await read());
    } catch (_) {
      return const Left(StorageFailure('guardian probe unreadable'));
    }
  }
}
