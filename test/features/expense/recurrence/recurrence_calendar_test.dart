import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_calendar.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';

/// Les cas partagés avec le serveur, copiés à l'octet.
final _vectors =
    jsonDecode(
          File(
            'test/fixtures/expense/recurrence-vectors.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

DateTime _day(Object? raw) => DateTime.parse(raw! as String);

Expense _e(
  String id,
  DateTime due, {
  ExpenseStatus status = ExpenseStatus.paid,
  DateTime? deletedAt,
  ExpenseRecurrence? recurrence,
}) => Expense(
  id: id,
  typeId: 't',
  title: 'Loyer $id',
  amountInCents: 100,
  currency: 'USD',
  status: status,
  expenseDate: due,
  clientUpdatedAt: due,
  deletedAt: deletedAt,
  recurrenceId: 's-1',
  recurrenceDueDate: due,
  recurrence: recurrence,
);

void main() {
  for (final c
      in (_vectors['schedules'] as List).cast<Map<String, dynamic>>()) {
    test('échéancier : ${c['name']}', () {
      final anchor = _day(c['anchorDate']);
      final frequency = ExpenseRecurrenceFrequency.fromWire(
        c['frequency'] as String,
      )!;
      final expected = c['expected'] as Map<String, dynamic>;
      final due = (expected['dueDates'] as List).map(_day).toList();
      expect([
        for (var n = 1; n <= due.length; n++)
          ExpenseRecurrenceCalendar.dueAt(anchor, frequency, n),
      ], due);
      for (final day in due) {
        expect(ExpenseRecurrenceCalendar.isDue(anchor, frequency, day), isTrue);
      }
      for (final day in (expected['notDueDates'] as List).map(_day)) {
        expect(
          ExpenseRecurrenceCalendar.isDue(anchor, frequency, day),
          isFalse,
        );
      }
    });
  }

  for (final c in (_vectors['series'] as List).cast<Map<String, dynamic>>()) {
    test('série : ${c['name']}', () {
      final entries = [
        for (final e in (c['expenses'] as List).cast<Map<String, dynamic>>())
          (
            dueDate: _day(e['dueDate']),
            status: ExpenseStatus.fromWire(e['status'] as String),
            deleted: e['deleted'] as bool,
          ),
      ];
      final next = ExpenseRecurrenceCalendar.nextDue(
        anchor: _day(c['anchorDate']),
        frequency: ExpenseRecurrenceFrequency.fromWire(
          c['frequency'] as String,
        )!,
        stopped: c['stopped'] as bool,
        entries: entries,
        skipped: (c['skippedDueDates'] as List).map(_day).toSet(),
      );
      final expected = c['expected'] as Map<String, dynamic>;
      final wanted = expected['nextDueDate'];
      expect(next, wanted == null ? isNull : _day(wanted));
      expect(
        ExpenseRecurrenceCalendar.isAnnounced(next, _day(c['today'])),
        expected['announced'],
      );
      final last = expected['lastExpenseDueDate'];
      final sustaining =
          entries
              .where(ExpenseRecurrenceCalendar.sustains)
              .map((e) => e.dueDate)
              .toList()
            ..sort();
      expect(sustaining.lastOrNull, last == null ? isNull : _day(last));
    });
  }

  group('vue du poste', () {
    final october = DateTime(2026, 10, 5);
    final november = DateTime(2026, 11, 5);
    final december = DateTime(2026, 12, 5);
    ExpenseRecurrence served({
      Set<DateTime> skips = const {},
      bool stop = false,
      DateTime? next,
    }) => ExpenseRecurrence(
      frequency: ExpenseRecurrenceFrequency.monthly,
      nextDueDate: next ?? november,
      pendingSkips: skips,
      stopPending: stop,
    );
    final today = DateTime(2026, 12, 26);

    test('part de l’échéance du serveur, qui connaît tous les sauts', () {
      final due = ExpenseRecurrenceSeries.announced([
        _e('o', october, recurrence: served(next: december)),
      ], today);
      expect(due.single.nextDueDate, december);
    });

    test('préparée ici, ou sautée ici, l’échéance avance sans attendre', () {
      final prepared = _e('n', november, status: ExpenseStatus.pending);
      final series = ExpenseRecurrenceSeries.announced([
        _e('o', october, recurrence: served()),
        prepared,
      ], today).single;
      expect(series.nextDueDate, december);
      expect(series.model, prepared);
      expect(
        ExpenseRecurrenceSeries.announced([
          _e('o', october, recurrence: served(skips: {november})),
        ], today).single.nextDueDate,
        december,
      );
    });

    test('arrêtée ici, elle ne s’annonce plus', () {
      expect(
        ExpenseRecurrenceSeries.announced([
          _e('o', october, recurrence: served(stop: true)),
        ], today),
        isEmpty,
      );
    });

    test('une origine supprimée porte encore la série', () {
      final series = ExpenseRecurrenceSeries.announced([
        _e(
          'o',
          october,
          deletedAt: today,
          recurrence: served(next: december),
        ),
        _e('n', november),
      ], today).single;
      expect(series.nextDueDate, december);
      expect(series.model.id, 'n');
    });

    test('la plus ancienne échéance passe devant', () {
      final other = Expense(
        id: 'x',
        typeId: 't',
        title: 'Eau',
        amountInCents: 1,
        currency: 'USD',
        status: ExpenseStatus.paid,
        expenseDate: october,
        clientUpdatedAt: october,
        recurrenceId: 's-2',
        recurrenceDueDate: october,
        recurrence: served(),
      );
      expect(
        ExpenseRecurrenceSeries.announced([
          _e('o', october, recurrence: served(next: december)),
          other,
        ], today).map((s) => s.origin.id),
        ['x', 'o'],
      );
    });
  });
}
