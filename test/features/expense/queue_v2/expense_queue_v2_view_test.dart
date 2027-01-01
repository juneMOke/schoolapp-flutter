import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/helpers/expense_queue_address.dart';

import 'queue_v2_fixtures.dart';

ExpenseQueueV2View _view([
  ExpenseQueueQuestion question = const ExpenseQueueQuestion(),
  List<Expense>? expenses,
]) => ExpenseQueueV2View.compute(
  snapshot: expenses == null ? queueDemo() : queueSnapshot(expenses),
  question: question,
  today: queueToday,
);

List<List<String>> _ids(ExpenseQueueV2View view) => [
  for (final day in view.days) [for (final e in day.expenses) e.id],
];

void main() {
  test('la file va du plus ancien au plus récent', () {
    final view = _view();
    expect(_ids(view), [
      ['0408', '0419'],
      ['0431'],
      ['0006'],
    ]);
    expect(view.days.first.lateCount, 2);
    expect(view.lateCount, 2);
    expect(view.remindedCount, 1);
  });

  test('en retard à sept jours, pas à six', () {
    final view = _view(const ExpenseQueueQuestion(), [
      queueRequest('six', 19),
      queueRequest('sept', 18),
    ]);
    expect(view.lateCount, 1);
    expect(view.days.first.expenses.single.id, 'sept');
  });

  test('une avance est dans la file, jamais dans les sommes', () {
    final view = _view();
    expect(view.pending.expenses, hasLength(4));
    expect(view.pending.offExpenseCount, 1);
    expect(view.pending.byCurrency['USD']!.amountInCents, 23800);
    expect(view.totals['USD']!.amountInCents, 23800);
    expect(view.totals['CDF']!.amountInCents, 23550000);
    expect(view.days.last.totals.values.every((t) => t.count == 0), isTrue);
  });

  test('tri Montant : dollars d’abord, puis le montant, sans conversion', () {
    final view =
        _view(const ExpenseQueueQuestion(sort: ExpenseQueueV2Sort.amount), [
          queueRequest('petit-fc', 25, cents: 100),
          queueRequest('gros-fc', 25, cents: 900000000),
          queueRequest('petit-usd', 25, cents: 100, currency: 'USD'),
          queueRequest('gros-usd', 25, cents: 5000, currency: 'USD'),
        ]);
    expect(_ids(view).single, ['gros-usd', 'petit-usd', 'gros-fc', 'petit-fc']);
  });

  test('tri Demandeur : un inconnu passe en dernier', () {
    final view =
        _view(const ExpenseQueueQuestion(sort: ExpenseQueueV2Sort.requester), [
          queueRequest('inconnu', 25, by: null),
          queueRequest('z', 25, by: 'Zola'),
          queueRequest('a', 25, by: 'ilunga'),
        ]);
    expect(_ids(view).single, ['a', 'z', 'inconnu']);
  });

  test('à viser : les déclarations payées en attente, la plus ancienne', () {
    final view = _view(const ExpenseQueueQuestion(tab: ExpenseQueueTab.visa));
    expect(_ids(view), [
      ['0501', '0502'],
      ['0503'],
    ]);
    expect(view.oldestVisaDays, 5);
    expect(view.visaedCount, 2);
    expect(view.recentVisaedCount, 1);
    expect(view.flaggedCount, 1);
  });

  test('visées sur 30 jours : le trentième jour est exclu', () {
    bool recent(DateTime at) => ExpenseQueueV2View.isRecentVisa(
      queueDeclaration('v', 1, visa: ExpenseVisaStatus.visaed, visaAt: at),
      today: queueToday,
    );
    expect(recent(DateTime.utc(2026, 8, 27, 9)), isTrue);
    expect(recent(DateTime.utc(2026, 8, 26, 9)), isFalse);
  });

  test('l’adresse rend la même question', () {
    const question = ExpenseQueueQuestion(
      tab: ExpenseQueueTab.visa,
      visa: ExpenseVisaList.visaed,
      recent: true,
    );
    final params = ExpenseQueueAddress.toParams(question, 2);
    expect(ExpenseQueueAddress.questionOf(params), question);
    expect(ExpenseQueueAddress.pageOf(params), 2);
    expect(
      ExpenseQueueAddress.questionOf(const {}),
      const ExpenseQueueQuestion(),
    );
  });
}
