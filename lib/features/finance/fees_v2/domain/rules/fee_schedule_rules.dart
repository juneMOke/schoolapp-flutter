import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_item.dart';

/// Un frais vu depuis une classe : le frais et ses échéances pour ce niveau.
class ClassFee extends Equatable {
  final FeeItem item;
  final List<FeeInstallment> installments;

  const ClassFee(this.item, this.installments);

  int get totalCents => installments.fold(0, (s, i) => s + i.amountInCents);

  Money get total => Money(totalCents, item.currency);

  @override
  List<Object?> get props => [item, installments];
}

/// Une échéance de l'échéancier de l'année, avec son frais.
class ScheduleEntry extends Equatable {
  final ClassFee fee;
  final FeeInstallment installment;

  const ScheduleEntry(this.fee, this.installment);

  Money get amount => Money(installment.amountInCents, fee.item.currency);

  @override
  List<Object?> get props => [fee.item.id, installment];
}

/// Un mois de l'échéancier (R8) : ses échéances et le cumul depuis le début
/// de l'année, par devise.
class ScheduleMonth extends Equatable {
  final DateTime month;
  final List<ScheduleEntry> entries;
  final MoneyBag cumulative;

  const ScheduleMonth({
    required this.month,
    required this.entries,
    required this.cumulative,
  });

  @override
  List<Object?> get props => [month, entries, cumulative];
}

/// Les repères et l'échéancier d'une classe (R7, R8), calculés sur la
/// tablette depuis la grille (contrat §1.4, vecteurs V5).
abstract final class FeeScheduleRules {
  /// Les frais d'un niveau, dans l'ordre de l'école puis par nom.
  static List<ClassFee> classFees(List<FeeItem> items, String levelId) => [
    for (final item in items)
      if (item.appliesTo(levelId)) ClassFee(item, item.installmentsOf(levelId)),
  ];

  /// Total de l'année, par devise — jamais additionné entre devises (A6).
  static MoneyBag total(List<ClassFee> fees) =>
      MoneyBag.sumBy(fees, (f) => f.total);

  static int installmentCount(List<ClassFee> fees) =>
      fees.fold(0, (s, f) => s + f.installments.length);

  static Iterable<ScheduleEntry> _entries(List<ClassFee> fees) sync* {
    for (final f in fees) {
      for (final i in f.installments) {
        yield ScheduleEntry(f, i);
      }
    }
  }

  /// « À payer à l'inscription » : les échéances dues au plus tard le jour
  /// de la rentrée (`dueDate ≤ début de l'année`, contrat §1.4, V5).
  static List<ScheduleEntry> atEnrollmentEntries(
    List<ClassFee> fees,
    DateTime? yearStart,
  ) {
    if (yearStart == null) return const [];
    final start = _day(yearStart);
    return [
      for (final e in _entries(fees))
        if (e.installment.dueDay != null &&
            !_day(e.installment.dueDay!).isAfter(start))
          e,
    ];
  }

  static MoneyBag atEnrollment(List<ClassFee> fees, DateTime? yearStart) =>
      MoneyBag.sumBy(atEnrollmentEntries(fees, yearStart), (e) => e.amount);

  /// Échue au jour [today] (jour de l'école) : le jour même compris — la règle
  /// d'exigibilité partagée (`InstallmentStanding.isDue`).
  /// Le barème ne connaît aucun paiement : seule la date compte, d'où un dû
  /// symbolique et rien de payé.
  static bool isDue(FeeInstallment i, DateTime today) =>
      InstallmentStanding.isDue(
        InstallmentFacts(
          expectedCents: 1,
          paidCents: 0,
          dueAt: i.dueDay?.toIso8601String(),
        ),
        today,
      );

  /// Les échéances échues au jour [today] (`dueDate ≤ J`, V5).
  static List<ScheduleEntry> dueEntries(List<ClassFee> fees, DateTime today) =>
      [
        for (final e in _entries(fees))
          if (isDue(e.installment, today)) e,
      ];

  /// « Déjà échu au {date} » : ce qu'un élève à jour a déjà dû payer (A4).
  static MoneyBag dueBy(List<ClassFee> fees, DateTime today) =>
      MoneyBag.sumBy(dueEntries(fees, today), (e) => e.amount);

  /// La prochaine échéance : la plus petite date strictement après
  /// aujourd'hui ; à date égale, le plus petit rang, puis l'ordre des frais
  /// (V5) ; `null` = « année terminée ».
  static ScheduleEntry? next(List<ClassFee> fees, DateTime today) {
    ScheduleEntry? best;
    final day = _day(today);
    for (final e in _entries(fees)) {
      final due = e.installment.dueDay;
      if (due == null || !_day(due).isAfter(day)) continue;
      if (best == null) {
        best = e;
        continue;
      }
      final c = _day(due).compareTo(_day(best.installment.dueDay!));
      if (c < 0 || (c == 0 && e.installment.rank < best.installment.rank)) {
        best = e;
      }
    }
    return best;
  }

  /// Toutes les échéances datées, par date, puis par ordre des frais.
  static List<ScheduleEntry> _ordered(List<ClassFee> fees) {
    final indexed = <(int, ScheduleEntry)>[];
    var n = 0;
    for (final e in _entries(fees)) {
      indexed.add((n++, e));
    }
    indexed.sort((a, b) {
      final da = a.$2.installment.dueDay;
      final db = b.$2.installment.dueDay;
      if (da == null && db == null) return a.$1.compareTo(b.$1);
      if (da == null) return 1;
      if (db == null) return -1;
      final c = da.compareTo(db);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
    return [for (final e in indexed) e.$2];
  }

  /// L'échéancier par mois, avec le cumul depuis le début de l'année (R8).
  /// Une échéance sans date ne se range dans aucun mois.
  static List<ScheduleMonth> months(List<ClassFee> fees) {
    final months = <ScheduleMonth>[];
    var running = <Money>[];
    List<ScheduleEntry>? current;
    DateTime? key;
    void close() {
      if (current == null) return;
      months.add(
        ScheduleMonth(
          month: key!,
          entries: current,
          cumulative: MoneyBag.of(running),
        ),
      );
    }

    for (final e in _ordered(fees)) {
      final due = e.installment.dueDay;
      if (due == null) continue;
      final m = DateTime(due.year, due.month);
      if (m != key) {
        close();
        key = m;
        current = [];
      }
      current!.add(e);
      running = [...running, e.amount];
    }
    close();
    return months;
  }

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
}
