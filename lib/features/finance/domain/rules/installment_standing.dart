/// L'état d'une tranche et d'un compte d'élève (spec Finances v2 ▸
/// Encaissement, R3).
///
/// Diffère de `computeExigibilite` (v1) : une tranche à venir déjà réglée est
/// **Payée**, et une tranche réglée en partie est un **Acompte**, échue ou non.
/// Le retard, lui, ne dépend que de l'échéance et du reste.
///
/// Exigible **le jour même** de son échéance (À régler), en retard à partir du
/// lendemain : la règle du fichier partagé `exigibility-vectors.json` (back),
/// que lisent aussi `settleDue` et le Recouvrement v3.
library;

import 'package:school_app_flutter/core/helpers/school_time.dart';

/// L'état affiché d'une tranche.
enum InstallmentStatus {
  /// Rien ne reste.
  paid,

  /// Réglée en partie.
  partial,

  /// Échue, rien n'est réglé.
  toSettle,

  /// Pas encore échue, rien n'est réglé (ou sans échéance).
  upcoming,
}

/// L'état d'un compte d'élève.
enum AccountStanding {
  /// Au moins une tranche est échue (le jour même compris) avec un reste :
  /// lecture littérale de R3, et ce que coche « Encaisser ces retards ».
  late,

  /// Rien d'échu ne reste dû, mais l'année n'est pas soldée.
  upToDate,

  /// Plus rien à payer.
  settled,
}

/// Une tranche telle que la règle la lit : montants en centimes de sa devise.
class InstallmentFacts {
  final int expectedCents;
  final int paidCents;

  /// L'échéance telle qu'elle est rangée (`due_at`, fin de journée UTC du
  /// jour choisi, ou `yyyy-MM-dd`).
  final String? dueAt;

  const InstallmentFacts({
    required this.expectedCents,
    required this.paidCents,
    required this.dueAt,
  });

  int get remainingCents {
    final rest = expectedCents - paidCents;
    return rest < 0 ? 0 : rest;
  }
}

abstract final class InstallmentStanding {
  /// Exigible au jour [today] (jour de l'école, cf. `SchoolTime.today`) :
  /// un reste, et une échéance au plus ce jour — le jour même compris, comme
  /// `settleDue` et le Recouvrement v3. Sans échéance, jamais exigible.
  static bool isDue(InstallmentFacts facts, DateTime today) {
    final due = SchoolTime.dueDay(facts.dueAt);
    return facts.remainingCents > 0 && due != null && !due.isAfter(_day(today));
  }

  /// En retard : un reste, et une échéance **passée** (le lendemain de
  /// l'échéance au plus tôt).
  static bool isLate(InstallmentFacts facts, DateTime today) =>
      daysLate(facts, today) > 0;

  /// Jours de retard : aujourd'hui − échéance, si un reste demeure et que
  /// l'échéance est passée ; 0 sinon (le jour même : « échue aujourd'hui »).
  static int daysLate(InstallmentFacts facts, DateTime today) {
    if (!isDue(facts, today)) return 0;
    return _day(today).difference(SchoolTime.dueDay(facts.dueAt)!).inDays;
  }

  static DateTime _day(DateTime day) => DateTime(day.year, day.month, day.day);

  static InstallmentStatus statusOf(InstallmentFacts facts, DateTime today) {
    if (facts.remainingCents == 0) return InstallmentStatus.paid;
    if (facts.paidCents > 0) return InstallmentStatus.partial;
    return isDue(facts, today)
        ? InstallmentStatus.toSettle
        : InstallmentStatus.upcoming;
  }

  static AccountStanding accountOf(
    Iterable<InstallmentFacts> installments,
    DateTime today,
  ) {
    var anyRemaining = false;
    for (final facts in installments) {
      if (isDue(facts, today)) return AccountStanding.late;
      if (facts.remainingCents > 0) anyRemaining = true;
    }
    return anyRemaining ? AccountStanding.upToDate : AccountStanding.settled;
  }
}
