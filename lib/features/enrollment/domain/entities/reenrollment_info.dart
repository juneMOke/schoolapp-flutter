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
  final String? previousLevelGroupName;
  final String? previousClassroomName;

  /// Issue N-1 posée à la main : `ADJOURNED | PROMOTED | REPEATING`.
  final String? outcome;

  /// Dernière classe de l'école : hors des « attendus » (R31).
  final bool lastLevel;

  /// Ligne de réinscription par classe de l'élève, s'il en a une (R23) :
  /// `PENDING`, `APPLIED`, `ALREADY_ENROLLED` ou `REJECTED`.
  final String? batchStatus;

  /// Code de refus de la ligne (`ADJOURNED`, `STUDENT_DEACTIVATED`…).
  final String? batchCode;

  /// Lien d'issue N-1 (geste « ajourné »), `null` si inconnu.
  final String? previousEnrollmentId;

  const ReenrollmentInfo({
    this.previousBalances = MoneyBag.empty,
    this.adjourned = false,
    this.previousLevelName,
    this.previousLevelGroupName,
    this.previousClassroomName,
    this.outcome,
    this.lastLevel = false,
    this.batchStatus,
    this.batchCode,
    this.previousEnrollmentId,
  });

  ReenrollmentInfo withBatch(String? status, String? code) => ReenrollmentInfo(
    previousBalances: previousBalances,
    adjourned: adjourned,
    previousLevelName: previousLevelName,
    previousLevelGroupName: previousLevelGroupName,
    previousClassroomName: previousClassroomName,
    outcome: outcome,
    lastLevel: lastLevel,
    batchStatus: status,
    batchCode: code,
    previousEnrollmentId: previousEnrollmentId,
  );

  bool get hasArrears =>
      previousBalances.entries.any((m) => m.amountInCents > 0);

  @override
  List<Object?> get props => [
    previousBalances,
    adjourned,
    previousLevelName,
    previousLevelGroupName,
    previousClassroomName,
    outcome,
    lastLevel,
    batchStatus,
    batchCode,
    previousEnrollmentId,
  ];
}
