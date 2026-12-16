import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';

/// R5 : la sonde en ligne des élèves désactivés qui reviennent.
abstract class ReturningCandidatesRepository {
  Future<Either<Failure, List<ReturningCandidate>>> find({
    required String lastName,
    required String surname,
    String? firstName,
  });
}
