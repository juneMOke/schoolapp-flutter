import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/former_student_source_reader.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';

class FirstEnrollmentRepositoryImpl implements FirstEnrollmentRepository {
  final FirstEnrollmentReadDao _dao;
  final FormerStudentSourceReader _formerSource;

  const FirstEnrollmentRepositoryImpl(this._dao, this._formerSource);

  @override
  Future<Either<Failure, FirstEnrollmentSnapshot>> load(
    String academicYearId,
  ) async {
    try {
      final rows = await _dao.rowsOf(academicYearId);
      final source = await _formerSource.formerStudentSource();
      return Right(FirstEnrollmentSnapshot(rows: rows, formerSource: source));
    } catch (e) {
      return Left(StorageFailure('Lecture de la liste impossible : $e'));
    }
  }
}
