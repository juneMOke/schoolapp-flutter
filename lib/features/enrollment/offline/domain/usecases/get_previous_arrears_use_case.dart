import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/previous_arrears_repository.dart';

class GetPreviousArrearsUseCase {
  final PreviousArrearsRepository _repository;

  const GetPreviousArrearsUseCase(this._repository);

  Future<Either<Failure, PreviousArrears>> call(String studentId) =>
      _repository.previousArrearsOf(studentId);
}
