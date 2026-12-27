import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';

/// Les absences « à retenir » choisies sur cette tablette : un repère de
/// l'écran, jamais envoyé, et qui ne change **aucun** montant.
abstract class HrAbsenceRetentionRepository {
  /// `agent|jour`, la clé des choix rendus par [ofMonth].
  static String keyOf(String staffMemberId, String day) =>
      '$staffMemberId|$day';

  /// Les choix du mois `AAAA-MM`.
  Future<Either<Failure, Set<String>>> ofMonth(String schoolId, String month);

  Future<Either<Failure, Unit>> retain(
    String schoolId,
    Iterable<({String staffMemberId, String day})> absences, {
    required int nowMs,
  });

  /// Justifier après coup efface le choix.
  Future<Either<Failure, Unit>> forget(
    String schoolId,
    String staffMemberId,
    String day,
  );
}
