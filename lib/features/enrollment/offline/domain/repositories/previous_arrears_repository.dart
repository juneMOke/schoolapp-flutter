import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';

/// Reste dû N-1 d'un élève, tel que la cohorte de réinscription l'a
/// descendu (R20, R21).
class PreviousArrears {
  /// Total par devise ; vide = à jour.
  final MoneyBag totals;

  /// Détail par frais ; vide quand le serveur ne l'a pas encore servi.
  final List<PreviousBalanceLine> lines;

  const PreviousArrears({required this.totals, required this.lines});

  static const none = PreviousArrears(totals: MoneyBag.empty, lines: []);

  bool get isEmpty => totals.entries.every((m) => m.amountInCents <= 0);
}

abstract class PreviousArrearsRepository {
  /// [PreviousArrears.none] si l'élève n'est pas dans la cohorte.
  Future<Either<Failure, PreviousArrears>> previousArrearsOf(String studentId);
}
