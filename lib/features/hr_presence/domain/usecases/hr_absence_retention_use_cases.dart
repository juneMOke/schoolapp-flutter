import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';

/// Oublie le choix « à retenir » d'une absence qu'on vient de justifier. Sans
/// école connue, il n'y a rien à oublier.
class ForgetHrAbsenceRetentionUseCase {
  final HrAbsenceRetentionRepository _repository;
  final CurrentUserContext _user;

  const ForgetHrAbsenceRetentionUseCase(this._repository, this._user);

  Future<Either<Failure, Unit>> call({
    required String staffMemberId,
    required String day,
  }) async {
    final schoolId = _user.schoolId;
    if (schoolId == null) return const Right(unit);
    try {
      await _repository.forget(schoolId, staffMemberId, day);
      return const Right(unit);
    } on Object {
      return const Left(
        StorageFailure("Le choix de retenue n'a pas pu être effacé."),
      );
    }
  }
}
