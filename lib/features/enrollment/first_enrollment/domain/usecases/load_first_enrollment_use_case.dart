import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';

/// Lit la liste Première inscription de l'année, sur la tablette.
class LoadFirstEnrollmentUseCase {
  final FirstEnrollmentRepository _repository;

  const LoadFirstEnrollmentUseCase(this._repository);

  Future<Either<Failure, FirstEnrollmentSnapshot>> call(
    String academicYearId,
  ) => _repository.load(academicYearId);
}
