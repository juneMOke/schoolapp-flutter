import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';

class PreviousArrearsRepositoryImpl implements PreviousArrearsRepository {
  final EnrollmentSeedDao _seedDao;

  const PreviousArrearsRepositoryImpl(this._seedDao);

  @override
  Future<Either<Failure, PreviousArrears>> previousArrearsOf(
    String studentId,
  ) async {
    try {
      final candidate = await _seedDao.findReenrollmentCandidateByStudentId(
        studentId,
      );
      if (candidate == null) return const Right(PreviousArrears.none);
      final lines = await _seedDao.previousBalanceLinesOf(studentId);
      return Right(
        PreviousArrears(totals: candidate.previousBalances, lines: lines),
      );
    } catch (_) {
      return const Left(StorageFailure('previous arrears unreadable'));
    }
  }
}
