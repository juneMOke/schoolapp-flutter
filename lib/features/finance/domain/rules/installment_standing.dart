/// L'état d'une tranche et d'un compte d'élève (spec Finances v2 ▸
/// Encaissement, R3).
///
/// Diffère de `computeExigibilite` (v1) : une tranche à venir déjà réglée est
/// **Payée**, et une tranche réglée en partie est un **Acompte**, échue ou non.
/// Le retard, lui, ne dépend que de l'échéance et du reste.
///
/// Échue **le jour même** de son échéance, comme l'exigible du Recouvrement v3
/// (`due_day <= today`, vecteurs partagés avec le back) : les deux écrans
/// doivent dire la même chose d'une même tranche.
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
  /// Au moins une tranche échue n'est pas soldée.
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
  /// Échue au jour [today] (jour de l'école, cf. `SchoolTime.today`) : son
  /// échéance est au plus ce jour. Sans échéance, jamais échue.
  static bool isDue(InstallmentFacts facts, DateTime today) {
    final due = SchoolTime.dueDay(facts.dueAt);
    return due != null && !due.isAfter(_day(today));
  }

  /// En retard : échue et pas soldée.
  static bool isLate(InstallmentFacts facts, DateTime today) =>
      facts.remainingCents > 0 && isDue(facts, today);

  /// Jours écoulés depuis l'échéance d'une tranche en retard (0 le jour même,
  /// et pour une tranche qui n'est pas en retard).
  static int daysLate(InstallmentFacts facts, DateTime today) {
    if (!isLate(facts, today)) return 0;
    return _day(today).difference(SchoolTime.dueDay(facts.dueAt)!).inDays;
  }

  static DateTime _day(DateTime day) => DateTime(day.year, day.month, day.day);

  static InstallmentStatus statusOf(InstallmentFacts facts, DateTime today) {
    if (facts.remainingCents == 0) return InstallmentStatus.paid;
    if (facts.paidCents > 0) return InstallmentStatus.partial;
    return isLate(facts, today)
        ? InstallmentStatus.toSettle
        : InstallmentStatus.upcoming;
  }

  static AccountStanding accountOf(
    Iterable<InstallmentFacts> installments,
    DateTime today,
  ) {
    var anyRemaining = false;
    for (final facts in installments) {
      if (isLate(facts, today)) return AccountStanding.late;
      if (facts.remainingCents > 0) anyRemaining = true;
    }
    return anyRemaining ? AccountStanding.upToDate : AccountStanding.settled;
  }
}
