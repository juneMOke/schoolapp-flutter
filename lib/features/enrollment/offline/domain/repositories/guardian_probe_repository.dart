import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';

/// Sonde des tuteurs à la saisie, sur les parents connus de la tablette :
/// « ce numéro appartient déjà à … » (R13) et « un parent du même nom existe
/// déjà » (R15). Le serveur revérifie au push.
abstract class GuardianProbeRepository {
  Future<Either<Failure, LocalParent?>> ownerOfPhone(
    String phone, {
    String? excludedParentId,
  });

  Future<Either<Failure, LocalParent?>> homonymOf({
    required String lastName,
    required String surname,
    required String firstName,
    String? excludedParentId,
  });
}
