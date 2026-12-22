import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/di/request_options_extra.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/enrollment/wizard/data/returning/returning_candidates_api.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidate.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/returning/returning_candidates_repository.dart';

class ReturningCandidatesRepositoryImpl
    implements ReturningCandidatesRepository {
  final ReturningCandidatesApi _api;

  const ReturningCandidatesRepositoryImpl(this._api);

  @override
  Future<Either<Failure, List<ReturningCandidate>>> find({
    required String lastName,
    required String surname,
    String? firstName,
  }) async {
    final first = firstName?.trim();
    final result = await guardOnline(
      () => _api.find(
        // Sans ce marqueur, l'appel part sans jeton : 403 muet.
        RequestOptionsExtra.auth(),
        lastName.trim(),
        surname.trim(),
        first == null || first.isEmpty ? null : first,
      ),
    );
    return result.map(
      (models) => [
        for (final m in models)
          if (m.toEntity() case final ReturningCandidate c) c,
      ],
    );
  }
}
