import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_assembler.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/rules/account_overview.dart';
import 'package:school_app_flutter/features/finance/domain/rules/installment_standing.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

AccountChargeRow row(
  String id, {
  String feeCode = 'TUITION',
  String label = 'Frais de scolarité',
  String currency = 'USD',
  required int expected,
  int paid = 0,
  String? dueAt,
  String? feeItemId,
  String? feeItemName,
  int? rank,
}) => (
  id: id,
  feeTariffId: null,
  feeItemId: feeItemId,
  feeItemName: feeItemName,
  feeCode: feeCode,
  label: label,
  currency: currency,
  expectedCents: expected,
  paidCents: paid,
  dueAt: dueAt,
  rank: rank,
  sortOrder: 0,
);

/// Le compte de Josué (maquette, au samedi 5 septembre 2026).
List<AccountChargeRow> josue() => [
  row(
    'ins',
    feeCode: 'REG',
    label: 'Frais d’inscription',
    currency: 'CDF',
    expected: 8500000,
    paid: 8500000,
    dueAt: '2026-08-20T23:59:59Z',
  ),
  row(
    't1',
    label: 'Frais de scolarité — T1',
    expected: 8000,
    dueAt: '2026-09-01T23:59:59Z',
  ),
  row(
    't2',
    label: 'Frais de scolarité — T2',
    expected: 8000,
    dueAt: '2027-01-15T23:59:59Z',
  ),
  row(
    't3',
    label: 'Frais de scolarité — T3',
    expected: 8000,
    dueAt: '2027-04-15T23:59:59Z',
  ),
  row(
    'fo',
    feeCode: 'SUPPLIES',
    label: 'Fournitures scolaires',
    expected: 4000,
    dueAt: '2026-09-01T23:59:59Z',
  ),
  row(
    'a1',
    feeCode: 'ACT',
    label: 'Activités — T1',
    expected: 1000,
    paid: 1000,
    dueAt: '2026-10-01T23:59:59Z',
  ),
  row(
    'a2',
    feeCode: 'ACT',
    label: 'Activités — T2',
    expected: 1000,
    paid: 1000,
    dueAt: '2027-02-01T23:59:59Z',
  ),
];

void main() {
  final today = DateTime(2026, 9, 5);

  group('regroupement en frais', () {
    test('par nature et devise, le nom commun des tranches', () {
      final fees = CashierAccountAssembler.feesOf(josue());
      expect(
        [for (final f in fees) f.name],
        [
          'Frais d’inscription',
          'Frais de scolarité',
          'Fournitures scolaires',
          'Activités',
        ],
      );
      expect(fees[1].installments, hasLength(3));
      expect(fees[1].costCents, 24000);
      expect(fees[0].settled, isTrue);
      expect(fees[1].percent, 0);
    });

    test('la fiche du frais (palier v207) l’emporte', () {
      final fees = CashierAccountAssembler.feesOf([
        row(
          'x',
          label: 'Minerval T1',
          expected: 100,
          feeItemId: 'f1',
          feeItemName: 'Minerval',
        ),
        row(
          'y',
          label: 'Minerval T2',
          expected: 100,
          feeItemId: 'f1',
          feeItemName: 'Minerval',
        ),
      ]);
      expect(fees.single.name, 'Minerval');
    });
  });

  group('Où en est Josué ?', () {
    final overview = AccountOverview.of(
      CashierAccountAssembler.feesOf(josue()),
      today,
    );

    test('2 retards, 120 \$ à régler maintenant, depuis 4 jours', () {
      expect(overview.standing, AccountStanding.late);
      expect(overview.late, hasLength(2));
      expect(overview.late.first.daysLate, 4);
      expect(overview.dueNow.amountIn('USD'), const Money(12000, 'USD'));
      expect(overview.dueNow.amountIn('CDF'), isNull);
    });

    test('les deux prochaines échéances, la plus proche d’abord', () {
      expect(
        [for (final d in overview.upcoming) d.installment.chargeId],
        ['t2', 't3'],
      );
    });

    test('totaux par devise et « 15 % du total » au taux du jour', () {
      expect(overview.cost.amountIn('USD'), const Money(30000, 'USD'));
      expect(overview.paid.amountIn('USD'), const Money(2000, 'USD'));
      expect(overview.remaining.amountIn('CDF'), const Money(0, 'CDF'));
      final rate = ExchangeRate(
        base: 'USD',
        quote: 'CDF',
        rateMicros: 2850 * ExchangeRate.scale,
        effectiveFrom: DateTime.utc(2026, 9, 1),
      );
      expect(overview.paidPercent(rate), 15);
      expect(overview.paidPercent(null), isNull);
    });
  });

  group('lecture SQL', () {
    late Database db;
    late CashierAccountDao dao;

    setUp(() async {
      db = await openFullOfflineDb();
      dao = CashierAccountDao(db);
    });
    tearDown(() async => db.close());

    test(
      'créances de l’année, annulées exclues, payé local compris, reports hors reçu',
      () async {
        Future<void> charge(
          String id, {
          String status = 'DUE',
          String year = 'ay',
        }) => db.insert('student_charges', {
          'id': id,
          'student_id': 's1',
          'academic_year_id': year,
          'fee_code': 'TUITION',
          'label': 'Scolarité',
          'expected_amount_in_cents': 8000,
          'amount_paid_in_cents': 1000,
          'currency': 'USD',
          'status': status,
          'installment_rank': 1,
        });
        await charge('c1');
        await charge('c2', status: 'CANCELLED');
        await charge('c3', year: 'other');
        await db.insert('payments', {
          'id': 'p1',
          'client_uuid': 'p1',
          'student_id': 's1',
          'paid_at': '2026-09-05T10:00:00Z',
          'sync_status': 'PENDING_SYNC',
        });
        await db.insert('payment_allocations', {
          'id': 'a1',
          'client_uuid': 'a1',
          'payment_id': 'p1',
          'student_charge_id': 'c1',
          'fee_code': 'TUITION',
          'student_charge_label': 'Scolarité',
          'amount_in_cents': 2000,
          'currency': 'USD',
        });
        // Un report d'une révision du barème n'est pas une ligne du reçu.
        await db.insert('payment_allocations', {
          'id': 'a2',
          'client_uuid': 'a2',
          'payment_id': 'p1',
          'student_charge_id': 'c9',
          'fee_code': 'TUITION',
          'student_charge_label': 'Scolarité',
          'amount_in_cents': 500,
          'currency': 'USD',
          'revision_id': 'r1',
        });
        await db.insert('generated_documents', {
          'id': 'd1',
          'doc_domain': 'PAYMENT',
          'payment_id': 'p1',
          'doc_type': 'RC',
          'number': 'FA-2026-0147',
        });

        final rows = await dao.chargesOf('s1', 'ay');
        expect([for (final r in rows) r.id], ['c1']);
        expect(rows.single.paidCents, 3000);
        expect(rows.single.rank, 1);
        expect(
          (await dao.chargesPaidBy(['p1']))['p1']!.map((l) => l.chargeId),
          ['c1'],
        );
        expect(await dao.receiptNumbers(['p1']), {'p1': 'FA-2026-0147'});
      },
    );

    test('le tuteur principal d’abord', () async {
      Future<void> parent(
        String id,
        String last, {
        bool primary = false,
      }) async {
        await db.insert('parents', {
          'id': id,
          'first_name': 'Sarah',
          'last_name': last,
          'phone_number': '+243845983765',
        });
        await db.insert('student_parent', {
          'student_id': 's1',
          'parent_id': id,
          'primary_guardian': primary ? 1 : 0,
        });
      }

      await parent('p1', 'Ali');
      await parent('p2', 'Banza', primary: true);
      final g = await dao.guardianOf('s1');
      expect(g?.lastName, 'Banza');
      expect(g?.phone, '+243845983765');
    });
  });
}
