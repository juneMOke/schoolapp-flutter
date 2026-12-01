import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Ce que la cohorte N-1 dit d'un élève à réinscrire (refonte Inscriptions
/// v1) : ses arriérés par devise, son issue N-1, sa classe N-1.
class ReenrollmentInfo extends Equatable {
  /// Arriérés N-1 par devise ; vide = « À jour ». Jamais convertis.
  final MoneyBag previousBalances;

  /// Ajourné, seconde session en attente (R24).
  final bool adjourned;
  final String? previousLevelName;
  final String? previousClassroomName;

  /// Dernière classe de l'école : hors des « attendus » (R31).
  final bool lastLevel;

  const ReenrollmentInfo({
    this.previousBalances = MoneyBag.empty,
    this.adjourned = false,
    this.previousLevelName,
    this.previousClassroomName,
    this.lastLevel = false,
  });

  bool get hasArrears =>
      previousBalances.entries.any((m) => m.amountInCents > 0);

  @override
  List<Object?> get props => [
    previousBalances,
    adjourned,
    previousLevelName,
    previousClassroomName,
    lastLevel,
  ];
}
