import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_register_query.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';

/// Ce que le Registre montre : tuiles, compteurs, jours — recalculé en
/// mémoire à chaque période ou filtre, jamais relu.
class ExpenseRegisterV2View extends Equatable {
  /// Dix jours par page (R3).
  static const int daysPerPage = 10;

  /// `null` = toutes dates.
  final ExpenseDateRange? range;

  /// Les tuiles suivent la période, jamais les filtres.
  final Map<ExpenseTile, ExpenseTileTotals> tiles;

  /// Les lignes de la période, avant les filtres.
  final int periodCount;
  final Map<String, int> countByType;
  final Map<ExpenseStatus, int> countByStatus;
  final Map<ExpenseVisaFilter, int> countByVisa;

  /// Les lignes filtrées et leur décaissé.
  final int count;
  final Map<String, ExpenseTally> disbursed;
  final List<ExpenseRegisterDay> days;

  const ExpenseRegisterV2View({
    required this.range,
    required this.tiles,
    required this.periodCount,
    required this.countByType,
    required this.countByStatus,
    required this.countByVisa,
    required this.count,
    required this.disbursed,
    required this.days,
  });

  int get pageCount => math.max(1, (days.length / daysPerPage).ceil());

  /// Une page au-delà de la dernière retombe sur la dernière.
  int clampPage(int page) => page.clamp(0, pageCount - 1);

  List<ExpenseRegisterDay> pageOf(int page) =>
      days.skip(clampPage(page) * daysPerPage).take(daysPerPage).toList();

  factory ExpenseRegisterV2View.compute({
    required ExpenseRegisterSnapshot snapshot,
    required ExpenseRegisterPeriod period,
    required ExpenseRegisterFilter filter,
    required DateTime today,
  }) {
    final types = snapshot.typesById;
    String? codeOf(Expense e) => types[e.typeId]?.code;
    final range = period.rangeOf(today: today, yearStart: snapshot.yearStart);
    final inPeriod = [
      for (final e in snapshot.expenses)
        if (isListed(e) &&
            (range == null || range.contains(ExpenseTiles.rankDay(e))))
          e,
    ]..sort(compare);
    final rows = [
      for (final e in inPeriod)
        if (filter.matches(e, types[e.typeId])) e,
    ];
    final counted = [
      for (final e in inPeriod)
        if (!e.isWithdrawn && !e.isDeclarationToRegularize) e,
    ];
    return ExpenseRegisterV2View(
      range: range,
      tiles: {
        for (final tile in ExpenseTile.values)
          tile: ExpenseTiles.read(tile, inPeriod, typeCodeOf: codeOf),
      },
      periodCount: inPeriod.length,
      countByType: ExpenseRegisterQuery.countByType(inPeriod),
      countByStatus: {
        for (final status in ExpenseStatus.values)
          status: counted.where((e) => e.status == status).length,
      },
      countByVisa: {
        for (final visa in ExpenseVisaFilter.values)
          visa: counted.where(visa.matches).length,
      },
      count: rows.length,
      disbursed: ExpenseTiles.read(
        ExpenseTile.disbursed,
        rows,
        typeCodeOf: codeOf,
      ).byCurrency,
      days: _group(rows, codeOf),
    );
  }

  /// Une dépense supprimée reste au registre, « annulée » (U9) — sauf si le
  /// serveur ne l'a jamais connue : rien n'a existé hors de ce poste.
  static bool isListed(Expense e) => !e.isWithdrawn || e.number != null;

  /// Le jour de rangement décroît ; dans un jour, l'ordre du registre.
  static int compare(Expense a, Expense b) {
    final byDay = ExpenseTiles.rankDay(b).compareTo(ExpenseTiles.rankDay(a));
    return byDay != 0 ? byDay : ExpenseRegisterQuery.compareWithinDay(a, b);
  }

  static List<ExpenseRegisterDay> _group(
    List<Expense> sorted,
    String? Function(Expense) codeOf,
  ) {
    final buckets = <String, List<Expense>>{};
    for (final e in sorted) {
      (buckets[ExpenseDay.format(ExpenseTiles.rankDay(e))] ??= []).add(e);
    }
    return [
      for (final rows in buckets.values)
        ExpenseRegisterDay.of(
          ExpenseTiles.rankDay(rows.first),
          rows,
          typeCodeOf: codeOf,
        ),
    ];
  }

  @override
  List<Object?> get props => [
    range,
    tiles,
    periodCount,
    countByType,
    countByStatus,
    countByVisa,
    count,
    disbursed,
    days,
  ];
}
