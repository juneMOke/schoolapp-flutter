import 'package:dartz/dartz.dart' show Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_view.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_address.dart';

class _Source extends Mock implements ExpenseSnapshotSource {}

class _Writes extends Mock implements ExpenseWrites {}

ExpenseType _type(String code) => ExpenseType(
  id: 't-$code',
  code: code,
  label: code,
  shortLabel: code,
  icon: 'power',
  colorHex: '#000000',
  softColorHex: '#FFFFFF',
  defaultCurrency: 'USD',
  sortOrder: 0,
  active: true,
);

Expense _expense(
  String id, {
  String code = 'ELECTRICITE',
  ExpenseStatus status = ExpenseStatus.pending,
  int day = 10,
  int? paidOn,
  int amount = 100,
  String? number = 'DEP-1',
  String title = 'Dépense',
  String? by,
  bool deleted = false,
}) => Expense(
  id: id,
  number: number,
  typeId: 't-$code',
  title: title,
  amountInCents: amount,
  currency: 'USD',
  status: status,
  expenseDate: DateTime(2026, 9, day),
  paidOn: paidOn == null ? null : DateTime(2026, 9, paidOn),
  recordedByName: by,
  clientUpdatedAt: DateTime.utc(2026, 9, day),
  deletedAt: deleted ? DateTime.utc(2026, 9, 12) : null,
);

ExpenseRegisterSnapshot _snapshot(List<Expense> expenses) =>
    ExpenseRegisterSnapshot(
      types: [_type('ELECTRICITE'), _type('STAFF_ADVANCE')],
      expenses: expenses,
      yearStart: DateTime(2026, 9, 3),
    );

ExpenseRegisterV2View _view(
  List<Expense> expenses, {
  ExpenseRegisterFilter filter = ExpenseRegisterFilter.none,
}) => ExpenseRegisterV2View.compute(
  snapshot: _snapshot(expenses),
  period: ExpenseRegisterPeriod.initial,
  filter: filter,
  today: DateTime(2026, 9, 15),
);

void main() {
  group('vue', () {
    test('une payée se range à son paiement, une demande à sa date', () {
      final view = _view([
        _expense('a', status: ExpenseStatus.paid, day: 2, paidOn: 14),
        _expense('b', day: 10),
      ]);
      expect([for (final d in view.days) d.day.day], [14, 10]);
    });

    test('supprimée : listée, hors compteurs ; jamais accusée : absente', () {
      final view = _view([
        _expense('a', deleted: true),
        _expense('b', deleted: true, number: null),
      ]);
      expect(view.count, 1);
      expect(view.tiles[ExpenseTile.pending]!.count, 0);
      expect(view.countByStatus[ExpenseStatus.pending], 0);
      expect(
        _view(
          [_expense('a', deleted: true)],
          filter: const ExpenseRegisterFilter(status: ExpenseStatus.pending),
        ).count,
        0,
      );
    });

    test('la tuile suit la période, pas les filtres', () {
      final view = _view([
        _expense('a', title: 'SNEL'),
        _expense('b', title: 'Craies'),
      ], filter: const ExpenseRegisterFilter(text: 'snel'));
      expect(view.count, 1);
      expect(view.tiles[ExpenseTile.pending]!.count, 2);
    });

    test('la recherche trouve le demandeur, sans accents ni casse', () {
      final view = _view([
        _expense('a', by: 'Ilunga Céline'),
        _expense('b', by: 'Moke'),
      ], filter: const ExpenseRegisterFilter(text: 'celine'));
      expect(view.count, 1);
    });

    test('une avance se liste sans compter dans l’en-tête du jour', () {
      final day = _view([
        _expense('a', code: 'STAFF_ADVANCE', status: ExpenseStatus.approved),
      ]).days.single;
      expect(day.approvedCount, 1);
      expect(day.hasNoAmount, isTrue);
    });

    test('dix jours par page, et une page trop loin retombe', () {
      final view = _view([
        for (var d = 1; d <= 12; d++) _expense('$d', day: d),
      ]);
      expect(view.pageCount, 2);
      expect(view.pageOf(0), hasLength(10));
      expect(view.pageOf(9), hasLength(2));
    });
  });

  test('une tuile bascule sans toucher aux types ni au texte', () {
    const start = ExpenseRegisterFilter(typeIds: {'t'}, text: 'x');
    for (final tile in ExpenseTile.values) {
      final on = start.toggleTile(tile);
      expect(on.activeTile, tile);
      expect(on.typeIds, {'t'});
      expect(on.toggleTile(tile), start);
    }
  });

  test('l’adresse fait l’aller-retour ; une plage incomplète ne vaut rien', () {
    final period = ExpenseRegisterPeriod.custom(
      ExpenseDateRange(from: DateTime(2026, 8, 6), to: DateTime(2026, 9, 5)),
    );
    const filter = ExpenseRegisterFilter(
      typeIds: {'b', 'a'},
      status: ExpenseStatus.paid,
      visa: ExpenseVisaFilter.flagged,
      text: 'snel',
    );
    final params = ExpenseRegisterAddress.toParams(period, filter, 2);
    expect(ExpenseRegisterAddress.periodOf(params), period);
    expect(ExpenseRegisterAddress.filterOf(params), filter);
    expect(ExpenseRegisterAddress.pageOf(params), 2);
    expect(
      ExpenseRegisterAddress.periodOf({
        'periode': 'custom',
        'du': '2026-09-01',
      }),
      isNull,
    );
  });

  group('cubit', () {
    late ExpenseRegisterMemory memory;
    late _Source source;
    setUp(() {
      memory = ExpenseRegisterMemory();
      source = _Source();
      when(() => source.read()).thenAnswer(
        (_) async =>
            Right(_snapshot([_expense('a', day: 10), _expense('b', day: 11)])),
      );
      when(() => source.watch(any())).thenReturn(() {});
    });

    Future<ExpenseRegisterV2Cubit> ready() async {
      final cubit = ExpenseRegisterV2Cubit(
        source: source,
        writes: _Writes(),
        memory: memory,
        today: () => DateTime(2026, 9, 15),
      );
      addTearDown(cubit.close);
      await cubit.load();
      return cubit;
    }

    test('jours repliés, dépliés pendant une recherche', () async {
      final cubit = await ready();
      expect(cubit.state.days.any(cubit.state.isOpen), isFalse);
      cubit.setFilter(const ExpenseRegisterFilter(text: 'dep'));
      expect(cubit.state.everyDayOpen, isTrue);
      cubit.toggleAll();
      expect(cubit.state.days.any(cubit.state.isOpen), isFalse);
      cubit.toggleAll();
      expect(cubit.state.everyDayOpen, isTrue);
    });

    test('une dépense qui vient de bouger ouvre son jour', () async {
      final cubit = await ready();
      final day = cubit.state.days.last;
      expect(cubit.state.isOpen(day), isFalse);
      cubit.reveal(day.expenses.first.id);
      expect(cubit.state.isOpen(cubit.state.days.last), isTrue);
      // Déjà ouvert : elle ne le referme pas.
      cubit.reveal(day.expenses.first.id);
      expect(cubit.state.isOpen(cubit.state.days.last), isTrue);
    });

    test('un renvoi ouvre sa liste une fois ; la croix rend la période de la '
        'session', () async {
      memory.handOff(
        const ExpenseRegisterHandoff(
          period: ExpenseRegisterPeriod(ExpenseRegisterScope.all),
          label: 'Tableau de bord',
          ids: {'a'},
        ),
      );
      final cubit = await ready();
      expect(cubit.state.view.count, 1);
      expect(cubit.state.everyDayOpen, isTrue);
      cubit.clearOrigin();
      expect(cubit.state.view.count, 2);
      expect(cubit.state.period, ExpenseRegisterPeriod.initial);
      expect(memory.takeHandoff(), isNull);
    });
  });
}
