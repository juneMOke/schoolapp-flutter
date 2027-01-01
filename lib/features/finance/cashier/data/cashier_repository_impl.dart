import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_read_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';

class CashierRepositoryImpl implements CashierRepository {
  final CashierReadDao _dao;
  final DeviceIdentityService _device;

  const CashierRepositoryImpl(this._dao, this._device);

  @override
  Future<Either<Failure, CashierSnapshot>> load(
    String academicYearId, {
    required DateTime schoolToday,
  }) async {
    try {
      final students = await _dao.studentsOf(academicYearId);
      final deviceId = await _device.getOrCreateDeviceId();
      // Minuit de l'école, relu comme un instant UTC.
      final from = DateTime.utc(
        schoolToday.year,
        schoolToday.month,
        schoolToday.day,
      ).subtract(SchoolTime.offset);
      final today = await _dao.collectedOn(
        deviceId: deviceId,
        from: from,
        to: from.add(const Duration(days: 1)),
      );
      return Right(
        CashierSnapshot(
          students: students,
          receiptsToday: today.receipts,
          collectedToday: today.amounts,
        ),
      );
    } catch (e) {
      return Left(StorageFailure('Lecture de l’encaissement impossible : $e'));
    }
  }
}
