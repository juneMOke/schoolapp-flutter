import 'package:school_app_flutter/features/expense/dashboard_v2/data/expense_overview_json.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_money.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_todo.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_block.dart';
import 'package:school_app_flutter/features/finance/data/models/stats_context_model.dart';

typedef _Json = ExpenseOverviewJson;

/// Le fil de `/expense-stats/overview` vers les entités.
abstract final class ExpenseOverviewWire {
  static ExpenseOverview overview(Object? raw) {
    final json = _Json.of(raw);
    return ExpenseOverview(
      context: StatsContextModel.fromJson(
        // Une école sans année scolaire répond quand même au jour et au mois.
        {...json.object('context').raw}
          ..update('schoolYear', (year) => year ?? '', ifAbsent: () => ''),
      ).toEntity(),
      academicYearId: json.textOrNull('academicYearId'),
      today: json.day('today'),
      salariesVisible: json.flag('salariesVisible'),
      currencies: [for (final c in json.list('currencies')) _currency(c)],
      toDate: _toDate(json.object('toDate')),
      todo: [
        for (final t in json.list('todo'))
          if (ExpenseTodoCode.fromWire(t.textOrNull('code')) case final code?)
            if (t.integer('count') > 0) _todo(code, t),
      ],
      benchmarks: _benchmarks(json.object('benchmarks')),
    );
  }

  static ExpenseOverviewCurrency _currency(_Json json) =>
      ExpenseOverviewCurrency(
        currency: json.text('currency').toUpperCase(),
        disbursed: _tally(json.object('disbursed')),
        ofWhichSalaries: switch (json.objectOrNull('ofWhichSalaries')) {
          final salaries? => _tally(salaries),
          null => null,
        },
        trend: _trend(json.object('trend')),
        series: [
          for (final b in json.list('series'))
            ExpenseOverviewBucket(
              key: b.text('key'),
              disbursed: b.integer('disbursed'),
              ofWhichSalaries: b.integerOrNull('ofWhichSalaries'),
              committed: b.integer('committed'),
              previousYear: b.integerOrNull('previousYear'),
              current: b.flag('current'),
            ),
        ],
        families: [for (final f in json.list('families')) _family(f)],
        sources: [
          for (final s in json.list('sources'))
            ExpenseOverviewSource(
              source: ExpenseFundingSource.fromWire(s.text('code')),
              tally: _tally(s),
            ),
        ],
        miscSharePercent: json.object('miscShare').integer('sharePercent'),
      );

  static ExpenseOverviewFamily _family(_Json json) => ExpenseOverviewFamily(
    code: json.text('code'),
    label: json.text('label'),
    accounts: json.textOrNull('accounts'),
    tally: _tally(json),
    sharePercent: json.integer('sharePercent'),
    types: [
      for (final (i, t) in json.list('types').indexed)
        ExpenseStatsTypeShare(
          typeId: t.text('typeId'),
          code: t.textOrNull('code'),
          label: t.textOrNull('label'),
          tally: _tally(t),
          sharePercent: t.integer('sharePercent'),
          rank: i + 1,
        ),
    ],
  );

  static ExpenseStatsTrend _trend(_Json json) => ExpenseStatsTrend(
    percent: json.integerOrNull('percent'),
    gap: ExpenseStatsTrendGap.fromWire(json.textOrNull('unavailableReason')),
    current: _span(json.objectOrNull('current')),
    previous: _span(json.objectOrNull('previous')),
  );

  static ExpenseStatsSpan? _span(_Json? json) => json == null
      ? null
      : ExpenseStatsSpan(
          from: json.day('from'),
          to: json.day('to'),
          amount: json.integer('amount'),
        );

  static ExpenseOverviewToDate _toDate(_Json json) => ExpenseOverviewToDate(
    toPay: _waiting(json.object('toPay')),
    pending: _waiting(json.object('pending')),
    toVisa: _waiting(json.object('toVisa')),
    flagged: _waiting(json.object('flagged')),
  );

  static ExpenseOverviewWaiting _waiting(_Json json) => ExpenseOverviewWaiting(
    byCurrency: _byCurrency(json),
    oldestDays: json.integerOrNull('oldestDays'),
    lateCount: json.integer('lateCount'),
  );

  static ExpenseOverviewTodo _todo(ExpenseTodoCode code, _Json json) =>
      ExpenseOverviewTodo(
        code: code,
        count: json.integer('count'),
        byCurrency: _byCurrency(json),
        oldestDays: json.integerOrNull('oldestDays'),
        high: json.textOrNull('severity')?.toUpperCase() == 'HIGH',
        expenseIds: (json.raw['expenseIds'] as List?)?.cast<String>().toSet(),
      );

  static ExpenseOverviewBenchmarks _benchmarks(_Json json) =>
      ExpenseOverviewBenchmarks(
        declarationCount: json.integer('declarationCount'),
        authorizationCount: json.integer('authorizationCount'),
        declarationSharePercent: json.integer('declarationSharePercent'),
        visaedCount: json.integer('visaedCount'),
        requestToDecisionDays: json.decimalOrNull('requestToDecisionDays'),
        approvalToPaymentDays: json.decimalOrNull('approvalToPaymentDays'),
        salariesSharePercent: json.raw['salaries'] == null
            ? null
            : {
                for (final s in json.list('salaries'))
                  s.text('currency').toUpperCase(): s.integer('sharePercent'),
              },
      );

  static Map<String, ExpenseStatsTally> _byCurrency(_Json json) => {
    for (final line in json.list('currencies'))
      line.text('currency').toUpperCase(): _tally(line),
  };

  static ExpenseStatsTally _tally(_Json json) => ExpenseStatsTally(
    amount: json.integer('amount'),
    count: json.integer('count'),
  );
}
