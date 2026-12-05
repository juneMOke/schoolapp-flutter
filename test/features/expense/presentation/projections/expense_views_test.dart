import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_register_query.dart';
import 'package:school_app_flutter/features/expense/presentation/projections/expense_register_view.dart';

// Samedi 12 septembre 2026.
final _today = DateTime(2026, 9, 12, 16);

ExpenseType _type(String id, int rank) => ExpenseType(
  id: id,
  code: id.toUpperCase(),
  label: 'Type $id',
  shortLabel: id,
  icon: 'layers',
  colorHex: '#8C8478',
  softColorHex: '#F1EFE9',
  defaultCurrency: 'USD',
  sortOrder: rank,
  active: true,
);

Expense _expense(
  String id, {
  required String day,
  String typeId = 'elec',
  int cents = 1000,
  String currency = 'USD',
  ExpenseStatus status = ExpenseStatus.paid,
  String? number,
}) => Expense(
  id: id,
  number: number,
  typeId: typeId,
  title: 'Dépense $id',
  amountInCents: cents,
  currency: currency,
  status: status,
  expenseDate: DateTime.parse(day),
  clientUpdatedAt: DateTime.utc(2026),
);

ExpenseRegisterSnapshot _snapshot(
  List<Expense> expenses, {
  ExchangeRate? rate,
}) => ExpenseRegisterSnapshot(
  types: [_type('elec', 0), _type('four', 1)],
  expenses: expenses,
  usdToCdf: rate,
);

void main() {
  group('ExpenseRegisterView', () {
    final rows = [
      for (var i = 0; i < 45; i++)
        _expense(
          'e$i',
          day: '2026-09-${(i % 12 + 1).toString().padLeft(2, '0')}',
          status: i.isEven ? ExpenseStatus.paid : ExpenseStatus.pending,
          typeId: i % 3 == 0 ? 'four' : 'elec',
        ),
      _expense('aout', day: '2026-08-31'),
    ];

    test(
      'période + palier : 45 lignes de septembre, 40 affichées, 5 restantes',
      () {
        final view = ExpenseRegisterView.compute(
          snapshot: _snapshot(rows),
          period: ExpensePeriod.initial,
          query: ExpenseQuery.none,
          limit: 40,
          today: _today,
        );
        expect(view.rows, hasLength(45));
        expect(view.remaining, 5);
        expect(view.groups.expand((g) => g.expenses), hasLength(40));
        // Le total ne compte QUE le ferme (23 lignes paires sur 45) : une
        // demande en attente n'est pas de l'argent sorti — mais elle reste
        // affichée dans le registre.
        expect(view.total.count, 23);
        expect(view.total.usdCents, 23 * 1000);
      },
    );

    test(
      'filtres en ET ; les compteurs de puces ignorent les autres filtres',
      () {
        final view = ExpenseRegisterView.compute(
          snapshot: _snapshot(rows),
          period: ExpensePeriod.initial,
          query: const ExpenseQuery(
            typeIds: {'four'},
            status: ExpenseStatus.pending,
          ),
          limit: 40,
          today: _today,
        );
        expect(
          view.rows.every(
            (e) => e.typeId == 'four' && e.status == ExpenseStatus.pending,
          ),
          isTrue,
        );
        expect(view.typeCounts['four'], 15);
        expect(view.typeCounts['elec'], 30);
      },
    );

    test('une journée coupée par le palier garde son effectif et son total '
        'entiers dans l’en-tête', () {
      // Toutes fermes : l'en-tête mesure ici le palier, pas le circuit.
      final view = ExpenseRegisterView.compute(
        snapshot: _snapshot([
          for (var i = 0; i < 45; i++)
            _expense(
              'e$i',
              day: '2026-09-${(i % 12 + 1).toString().padLeft(2, '0')}',
              typeId: i % 3 == 0 ? 'four' : 'elec',
            ),
        ]),
        period: ExpensePeriod.initial,
        query: ExpenseQuery.none,
        limit: 40,
        today: _today,
      );
      // 3 + 3 + 3 + 7 × 4 = 37 lignes avant le 2 septembre : le palier en
      // montre 3 sur 4.
      final cut = view.groups.last;
      expect(ExpenseDay.format(cut.day), '2026-09-02');
      expect(cut.expenses, hasLength(3));
      final day = view.dayTotals['2026-09-02']!;
      expect(day.count, 4);
      expect(day.usdCents, 4 * 1000);
    });
  });
}
