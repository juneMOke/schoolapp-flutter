import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/hr_presence/domain/repositories/hr_absence_retention_repository.dart';

/// Les absences « à retenir » de la tablette : lire celles d'un mois, en
/// retenir, en oublier une.
class HrAbsenceRetentionUseCases {
  final HrAbsenceRetentionRepository _repository;

  const HrAbsenceRetentionUseCases(this._repository);

  static String keyOf(String staffMemberId, String day) =>
      HrAbsenceRetentionRepository.keyOf(staffMemberId, day);

  Future<Either<Failure, Set<String>>> ofMonth(String schoolId, String month) =>
      _repository.ofMonth(schoolId, month);

  Future<Either<Failure, Unit>> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  }) => _repository.retain(schoolId, absences, nowMs: nowMs);

  Future<Either<Failure, Unit>> forget(
    String schoolId,
    String staffMemberId,
    String day,
  ) => _repository.forget(schoolId, staffMemberId, day);
}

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
    return schoolId == null
        ? const Right(unit)
        : _repository.forget(schoolId, staffMemberId, day);
  }
}
