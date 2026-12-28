import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/refund_due_dto.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/refund_due_dao.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_dao.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_account_repository_impl.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/helpers/receipt_from_account.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_charge_seed_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_ledger_read_dao.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_exchange_rates_use_case.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';

class _Ids implements IdGenerator {
  var _n = 0;

  @override
  String newId() => 'id-${_n++}';
}

class _Rates extends Mock implements GetExchangeRatesUseCase {}

/// Le flux des pièces : ce qu'il a appris des reçus des autres postes.
class _Receipts implements PaymentReceiptResolver {
  final numbers = <String, String>{};

  @override
  Future<PaymentReceiptReference> resolve(String paymentId) async =>
      PaymentReceiptReference(number: numbers[paymentId]);
}

void main() {
  late Database db;
  late CashierAccountRepositoryImpl repository;
  late _Receipts receipts;

  setUp(() async {
    db = await openFullOfflineDb();
    receipts = _Receipts();
    repository = CashierAccountRepositoryImpl(
      CashierAccountDao(db),
      FinanceLedgerReadDao(db),
      _Rates(),
      RefundDueDao(db),
      receipts,
    );
    await db.insert('students', {
      'id': 's1',
      'first_name': 'Josué',
      'last_name': 'BANZA',
      'surname': 'KASONGO',
      'gender': 'MALE',
      'date_of_birth': '2014-01-01',
      'updated_at': 0,
    });
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 's1',
      'academic_year_id': 'ay',
      'status': 'COMPLETED',
      'enrollment_type': 'FIRST',
      'enrollment_date': '2026-09-01',
      'sync_status': 'SYNCED',
      'updated_at': 0,
    });
    for (final (id, paid) in [('t1', 8000), ('t2', 3000)]) {
      await db.insert('student_charges', {
        'id': id,
        'student_id': 's1',
        'academic_year_id': 'ay',
        'fee_code': 'TUITION',
        'label': 'Scolarité $id',
        'expected_amount_in_cents': 8000,
        'amount_paid_in_cents': paid,
        'currency': 'USD',
        'status': 'PARTIAL',
      });
    }
  });
  tearDown(() => db.close());

  Future<void> pay(
    String id,
    String at,
    Map<String, int> shares, {
    List<Map<String, Object?>> tenders = const [],
  }) async {
    await db.insert('payments', {
      'id': id,
      'client_uuid': id,
      'student_id': 's1',
      'academic_year_id': 'ay',
      'method': 'CASH',
      'paid_at': at,
      'sync_status': 'SYNCED',
    });
    for (final e in shares.entries) {
      await db.insert('payment_allocations', {
        'id': '$id-${e.key}',
        'client_uuid': '$id-${e.key}',
        'payment_id': id,
        'student_charge_id': e.key,
        'fee_code': 'TUITION',
        'student_charge_label': e.key,
        'amount_in_cents': e.value,
        'currency': 'USD',
      });
    }
    for (final (i, t) in tenders.indexed) {
      await db.insert('payment_tenders', {
        'id': '$id-t$i',
        'client_uuid': '$id-t$i',
        'payment_id': id,
        'pivot_currency': 'USD',
        ...t,
      });
    }
  }

  Future<CashierAccount> load() async => (await repository.load(
    's1',
    'ay',
  )).fold((f) => throw StateError('$f'), id);

  AccountPayment of(CashierAccount a, String id) =>
      a.payments.firstWhere((p) => p.id == id);

  test('soldé ou acompte : l’état juste après chaque versement', () async {
    await pay('p1', '2026-09-01T10:00:00Z', {'t1': 5000});
    await pay('p2', '2026-09-02T10:00:00Z', {'t1': 3000});
    await pay('p3', '2026-09-03T10:00:00Z', {'t2': 3000});
    final a = await load();
    expect(of(a, 'p1').allocations.single.settled, isFalse);
    expect(of(a, 'p2').allocations.single.settled, isTrue);
    expect(of(a, 'p3').allocations.single.settled, isFalse);
    expect(of(a, 'p2').allocations.single.total, const Money(8000, 'USD'));
  });

  test('reçu d’un autre poste : son numéro vient du flux des pièces', () async {
    await pay('p1', '2026-09-01T10:00:00Z', {'t1': 5000});
    await pay('p2', '2026-09-02T10:00:00Z', {'t1': 3000});
    await db.update('payments', {'receipt_id': 'doc'});
    receipts.numbers['p1'] = 'CF-RC-2627-000279';
    final a = await load();
    expect(of(a, 'p1').receiptNumber, 'CF-RC-2627-000279');
    // Pièce pas encore descendue : le reçu existe, sans numéro inventé.
    expect(of(a, 'p2').receiptNumber, isNull);
    expect(of(a, 'p2').receiptIssued, isTrue);
  });

  test('un versement en francs montre les francs reçus et son taux', () async {
    await pay(
      'p1',
      '2026-09-01T10:00:00Z',
      {'t1': 3300},
      tenders: [
        {
          'amount_in_cents': 9400000,
          'currency': 'CDF',
          'rate_micros': 2850000000,
        },
      ],
    );
    final p = of(await load(), 'p1');
    expect(p.amounts.entries, [const Money(9400000, 'CDF')]);
    expect(p.convertedFrom, 'USD');
    expect(p.rate, 2850);
  });

  test('dollars et francs : la fiche porte les deux', () async {
    await pay(
      'p1',
      '2026-09-01T10:00:00Z',
      {'t1': 5000, 't2': 3000},
      tenders: [
        {'amount_in_cents': 5000, 'currency': 'USD'},
        {
          'amount_in_cents': 8550000,
          'currency': 'CDF',
          'rate_micros': 2850000000,
        },
      ],
    );
    final a = await load();
    final m = receiptFromAccountPayment(a, of(a, 'p1'), 'ay');
    expect(
      m.received,
      unorderedEquals(const [Money(5000, 'USD'), Money(8550000, 'CDF')]),
    );
    expect(m.isConverted, isTrue);
  });

  test(
    'annulé sur la tablette : barré tout de suite, avec son motif',
    () async {
      await pay('p1', '2026-09-01T10:00:00Z', {'t1': 5000});
      await db.insert('payment_corrections', {
        'id': 'c1',
        'payment_id': 'p1',
        'student_id': 's1',
        'reason_code': 'WRONG_AMOUNT',
        'client_cancelled_at': '2026-09-01T11:00:00Z',
        'status': 'PENDING',
        'created_at': DateTime.utc(2026, 9, 1, 11).millisecondsSinceEpoch,
      });
      final a = await load();
      final p = of(a, 'p1');
      expect(p.cancelled, isTrue);
      expect(p.allocations.single.settled, isNull);
      final m = receiptFromAccountPayment(a, p, 'ay');
      expect(m.isCancelled, isTrue);
      expect(m.cancellation?.at, DateTime.utc(2026, 9, 1, 11));
      expect(m.cancellation?.reasonCode, 'WRONG_AMOUNT');
    },
  );

  test('remboursements à faire : seulement les dus, par devise', () async {
    final page = RefundDuePageDto.fromJson({
      'items': [
        for (final (id, cents, cur, status) in [
          ('r1', 2000, 'USD', 'DUE'),
          ('r2', 500000, 'CDF', 'DUE'),
          ('r3', 900, 'USD', 'CANCELLED'),
          ('r4', 700, 'USD', 'SETTLED'),
        ])
          {
            'id': id,
            'studentId': 's1',
            'academicYearId': 'ay',
            'currency': cur,
            'amountInCents': cents,
            'status': status,
          },
        {'id': 'illisible'},
      ],
      'nextCursor': 'c',
      'hasMore': false,
      'serverTime': '2026-09-05T10:00:00Z',
    });
    final dao = RefundDueDao(db);
    await dao.applyPulled(page.items, 1);
    await dao.applyPulled(page.items, 2);
    expect(
      (await load()).refundsDue.entries,
      unorderedEquals(const [Money(2000, 'USD'), Money(500000, 'CDF')]),
    );
  });

  test('un frais retiré du barème ne facture plus un nouvel élève', () async {
    for (final (id, archived) in [('vivant', 0), ('retire', 1)]) {
      await db.insert('ref_fee_tariffs', {
        'id': id,
        'academic_year_id': 'ay',
        'school_level_id': 'l1',
        'fee_code': id,
        'label': id,
        'amount_in_cents': 1000,
        'currency': 'USD',
        'archived': archived,
        'fee_item_id': 'f-$id',
        'installment_rank': 1,
      });
    }
    final charges = await FinanceChargeSeedDao(db, _Ids())
        .initializeChargesForStudent(
          studentId: 's2',
          academicYearId: 'ay',
          schoolLevelId: 'l1',
          dueFallback: '2027-07-01',
          nowMs: 0,
        );
    expect([for (final c in charges) c.feeTariffId], ['vivant']);
    final row = (await db.query(
      'student_charges',
      where: 'student_id = ?',
      whereArgs: ['s2'],
    )).single;
    expect(row['fee_item_id'], 'f-vivant');
    expect(row['installment_rank'], 1);
  });
}
