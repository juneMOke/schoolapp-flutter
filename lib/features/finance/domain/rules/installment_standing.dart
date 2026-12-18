/// L'état d'une tranche et d'un compte d'élève (spec Finances v2 ▸
/// Encaissement, R3).
///
/// Diffère de `computeExigibilite` (v1) : une tranche à venir déjà réglée est
/// **Payée**, et une tranche réglée en partie est un **Acompte**, échue ou non.
/// Le retard, lui, ne dépend que de l'échéance et du reste.
library;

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

  /// L'échéance telle qu'elle circule (fin de journée UTC du jour choisi).
  final DateTime? dueAt;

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
  /// Le jour calendaire d'une échéance : celui de sa date UTC, car le serveur
  /// la range en fin de journée UTC — la lire en heure locale la décalerait
  /// d'un jour à Kinshasa.
  static DateTime? dueDay(DateTime? dueAt) {
    if (dueAt == null) return null;
    final utc = dueAt.toUtc();
    return DateTime(utc.year, utc.month, utc.day);
  }

  /// Nombre de jours de retard au jour [today] (date locale) : 0 si la tranche
  /// n'est pas échue ou rien n'en reste. Échue le lendemain de son échéance.
  static int daysLate(InstallmentFacts facts, DateTime today) {
    final due = dueDay(facts.dueAt);
    if (due == null || facts.remainingCents == 0) return 0;
    final day = DateTime(today.year, today.month, today.day);
    final days = day.difference(due).inDays;
    return days > 0 ? days : 0;
  }

  static bool isLate(InstallmentFacts facts, DateTime today) =>
      daysLate(facts, today) > 0;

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
