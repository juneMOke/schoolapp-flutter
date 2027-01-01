import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Un élève de la liste de l'Encaissement v2 (spec R2) : qui il est, sa
/// classe, ce qu'il a déjà payé et ce qui lui reste, par devise.
///
/// « Classe » est le **niveau** de l'élève : le barème est fixé par niveau
/// (décision du 16/12) et la spec nomme ainsi ses classes (« 1ère primaire »).
class CashierStudent extends Equatable {
  final String studentId;
  final String enrollmentId;
  final String lastName;
  final String surname;
  final String firstName;

  /// Matricule annuel, sinon le matricule classique ; `null` sans l'un ni
  /// l'autre.
  final String? matricule;

  /// Le classique, écrit sur les papiers d'avant : il ne s'affiche plus quand
  /// l'annuel existe, mais la recherche le reconnaît toujours.
  final String? classicMatricule;

  final String? levelId;
  final String? levelName;
  final int levelOrder;
  final String? cycleId;
  final String? cycleName;

  /// Le code du cycle : sa teinte (`cycleColorForCode`).
  final String? cycleCode;
  final int cycleOrder;

  /// Désactivé sur l'année : listé et encaissable, comme en v1 (une dette
  /// se règle encore après un départ).
  final bool suspended;

  /// Versements en vigueur, ceux pas encore envoyés compris.
  final MoneyBag paid;

  /// Somme, créance par créance, de `max(0, dû − payé)` : un trop-perçu sur
  /// une tranche ne couvre jamais l'impayé d'une autre (comme le
  /// Recouvrement v3).
  final MoneyBag remaining;

  const CashierStudent({
    required this.studentId,
    required this.enrollmentId,
    required this.lastName,
    required this.surname,
    required this.firstName,
    required this.matricule,
    this.classicMatricule,
    required this.levelId,
    required this.levelName,
    required this.levelOrder,
    required this.cycleId,
    required this.cycleName,
    this.cycleCode,
    required this.cycleOrder,
    required this.suspended,
    required this.paid,
    required this.remaining,
  });

  /// « Rien à payer » : tout est soldé, ou l'élève n'a aucune créance.
  bool get nothingToPay => remaining.withoutZeros.isEmpty;

  @override
  List<Object?> get props => [
    studentId,
    enrollmentId,
    lastName,
    surname,
    firstName,
    matricule,
    classicMatricule,
    levelId,
    levelName,
    levelOrder,
    cycleId,
    cycleName,
    cycleCode,
    cycleOrder,
    suspended,
    paid,
    remaining,
  ];
}
