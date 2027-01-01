import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';

enum ExpenseQueueTab { requests, visa }

enum ExpenseQueueV2Sort { oldest, amount, requester }

enum ExpenseVisaList { toVisa, visaed, flagged }

/// Ce que l'écran demande à la file.
class ExpenseQueueQuestion extends Equatable {
  final ExpenseQueueTab tab;
  final ExpenseQueueV2Sort sort;
  final ExpenseVisaList visa;

  /// « Visée », limitée aux 30 derniers jours quand on y vient par la tuile.
  final bool recent;

  const ExpenseQueueQuestion({
    this.tab = ExpenseQueueTab.requests,
    this.sort = ExpenseQueueV2Sort.oldest,
    this.visa = ExpenseVisaList.toVisa,
    this.recent = false,
  });

  /// Le plus ancien d'abord : ce qui attend. Le reste se lit du plus récent.
  bool get oldestFirst => switch (tab) {
    ExpenseQueueTab.requests => sort == ExpenseQueueV2Sort.oldest,
    ExpenseQueueTab.visa => visa == ExpenseVisaList.toVisa,
  };

  ExpenseQueueQuestion copyWith({
    ExpenseQueueTab? tab,
    ExpenseQueueV2Sort? sort,
    ExpenseVisaList? visa,
    bool? recent,
  }) => ExpenseQueueQuestion(
    tab: tab ?? this.tab,
    sort: sort ?? this.sort,
    visa: visa ?? this.visa,
    recent: recent ?? this.recent,
  );

  @override
  List<Object?> get props => [tab, sort, visa, recent];
}

/// La file de Validations : tuiles, compteurs et jours, toutes dates
/// confondues — une demande du mois dernier attend toujours.
class ExpenseQueueV2View extends Equatable {
  static const int daysPerPage = 10;
  static const int recentDays = 30;

  final ExpenseTileTotals pending;
  final ExpenseTileTotals toPay;
  final ExpenseTileTotals toVisa;
  final int lateCount;
  final int remindedCount;

  /// L'attente de la plus ancienne déclaration à viser ; `null` : aucune.
  final int? oldestVisaDays;
  final int visaedCount;
  final int recentVisaedCount;
  final int flaggedCount;
  final List<ExpenseQueueV2Day> days;
  final Map<String, ExpenseTally> totals;

  const ExpenseQueueV2View({
    required this.pending,
    required this.toPay,
    required this.toVisa,
    required this.lateCount,
    required this.remindedCount,
    required this.oldestVisaDays,
    required this.visaedCount,
    required this.recentVisaedCount,
    required this.flaggedCount,
    required this.days,
    required this.totals,
  });

  int get pageCount => math.max(1, (days.length / daysPerPage).ceil());

  int clampPage(int page) => page.clamp(0, pageCount - 1);

  List<ExpenseQueueV2Day> pageOf(int page) =>
      days.skip(clampPage(page) * daysPerPage).take(daysPerPage).toList();

  factory ExpenseQueueV2View.compute({
    required ExpenseRegisterSnapshot snapshot,
    required ExpenseQueueQuestion question,
    required DateTime today,
  }) {
    final types = snapshot.typesById;
    String? codeOf(Expense e) => types[e.typeId]?.code;
    ExpenseTileTotals read(ExpenseTile tile) =>
        ExpenseTiles.read(tile, snapshot.expenses, typeCodeOf: codeOf);

    final pending = read(ExpenseTile.pending);
    final toVisa = read(ExpenseTile.toVisa);
    final flagged = read(ExpenseTile.flagged).expenses;
    final visaed = [
      for (final e in read(ExpenseTile.disbursed).expenses)
        if (e.visaStatus == ExpenseVisaStatus.visaed) e,
    ];
    final recent = [
      for (final e in visaed)
        if (isRecentVisa(e, today: today)) e,
    ];
    final ages = [
      for (final e in toVisa.expenses) ?ExpenseAge.of(e, today: today)?.days,
    ];
    final rows = switch ((question.tab, question.visa)) {
      (ExpenseQueueTab.requests, _) => pending.expenses,
      (_, ExpenseVisaList.toVisa) => toVisa.expenses,
      (_, ExpenseVisaList.visaed) => question.recent ? recent : visaed,
      (_, ExpenseVisaList.flagged) => flagged,
    };
    return ExpenseQueueV2View(
      pending: pending,
      toPay: read(ExpenseTile.toPay),
      toVisa: toVisa,
      lateCount: pending.expenses
          .where((e) => ExpenseAge.of(e, today: today)?.isLate ?? false)
          .length,
      remindedCount: pending.expenses.where((e) => e.reminderCount > 0).length,
      oldestVisaDays: ages.isEmpty ? null : ages.reduce(math.max),
      visaedCount: visaed.length,
      recentVisaedCount: recent.length,
      flaggedCount: flagged.length,
      days: _group(rows, question, today, codeOf),
      totals: ExpenseQueueV2Day.tally(rows, codeOf),
    );
  }

  /// `visaAt` dans les 30 derniers jours de l'école (contrat v2 §3).
  static bool isRecentVisa(Expense e, {required DateTime today}) {
    final at = e.visaAt;
    return at != null &&
        ExpenseAge.sinceInstant(at, today: today).days < recentDays;
  }

  static DateTime _submitted(Expense e) => e.submittedAt ?? e.clientUpdatedAt;

  /// Une demande se range au jour de son dépôt — celui dont part son
  /// attente —, une déclaration au jour du décaissement.
  static DateTime dayOf(Expense e) => e.isDeclaration
      ? ExpenseDay.of(e.paidOn ?? e.expenseDate)
      : SchoolTime.today(_submitted(e));

  static List<ExpenseQueueV2Day> _group(
    List<Expense> rows,
    ExpenseQueueQuestion question,
    DateTime today,
    String? Function(Expense) codeOf,
  ) {
    final buckets = <String, List<Expense>>{};
    for (final e in rows) {
      (buckets[ExpenseDay.format(dayOf(e))] ??= []).add(e);
    }
    // `AAAA-MM-JJ` : l'ordre des clés est celui des jours.
    final keys = buckets.keys.toList()..sort();
    return [
      for (final key in question.oldestFirst ? keys : keys.reversed)
        ExpenseQueueV2Day.of(
          dayOf(buckets[key]!.first),
          buckets[key]!..sort((a, b) => _compare(a, b, question)),
          today: today,
          typeCodeOf: codeOf,
        ),
    ];
  }

  static int _compare(Expense a, Expense b, ExpenseQueueQuestion question) {
    final sort = question.tab == ExpenseQueueTab.requests
        ? question.sort
        : ExpenseQueueV2Sort.oldest;
    final first = switch (sort) {
      ExpenseQueueV2Sort.oldest => 0,
      ExpenseQueueV2Sort.amount => _byAmount(a, b),
      ExpenseQueueV2Sort.requester => _byRequester(a, b),
    };
    if (first != 0) return first;
    final bySubmission = _submitted(a).compareTo(_submitted(b));
    return bySubmission != 0 ? bySubmission : a.id.compareTo(b.id);
  }

  /// Les dollars d'abord, puis le montant : jamais de conversion (Q10).
  static int _byAmount(Expense a, Expense b) {
    if (a.currency != b.currency) {
      if (a.currency == 'USD') return -1;
      if (b.currency == 'USD') return 1;
      return a.currency.compareTo(b.currency);
    }
    return b.amountInCents.compareTo(a.amountInCents);
  }

  /// Un demandeur inconnu de ce poste passe en dernier.
  static int _byRequester(Expense a, Expense b) {
    final (x, y) = (a.recordedByName, b.recordedByName);
    if (x == null || y == null) return x == y ? 0 : (x == null ? 1 : -1);
    return x.toLowerCase().compareTo(y.toLowerCase());
  }

  @override
  List<Object?> get props => [
    pending,
    toPay,
    toVisa,
    lateCount,
    remindedCount,
    oldestVisaDays,
    visaedCount,
    recentVisaedCount,
    flaggedCount,
    days,
    totals,
  ];
}
