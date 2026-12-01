import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/guardian_probe_repository.dart';

/// Sonde de l'étape Tuteurs (R13, R15). Une lecture illisible ne bloque
/// jamais la saisie : l'appelant traite l'échec comme « rien trouvé ».
class ProbeGuardianUseCase {
  final GuardianProbeRepository _repository;

  const ProbeGuardianUseCase(this._repository);

  Future<Either<Failure, LocalParent?>> ownerOfPhone(
    String phone, {
    String? excludedParentId,
  }) => _repository.ownerOfPhone(phone, excludedParentId: excludedParentId);

  Future<Either<Failure, LocalParent?>> homonymOf({
    required String lastName,
    required String surname,
    required String firstName,
    String? excludedParentId,
  }) => _repository.homonymOf(
    lastName: lastName,
    surname: surname,
    firstName: firstName,
    excludedParentId: excludedParentId,
  );
}
