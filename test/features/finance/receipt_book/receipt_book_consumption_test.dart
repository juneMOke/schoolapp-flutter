import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_receipt_lookup_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/finance_offline_repository_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_range.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../offline_full_db.dart';

class _SyncEngine extends Mock implements SyncEngine {}

/// FAC-01 — un encaissement prend le prochain numéro du carnet, dans sa
/// propre transaction, et le pousse au serveur.
void main() {
  late Database db;
  late FinanceOfflineRepositoryImpl repo;
  String? enrolled = 'dev-1';

  setUp(() async {
    db = await openFullOfflineDb();
    enrolled = 'dev-1';
    final sync = _SyncEngine();
    when(() => sync.flush()).thenAnswer((_) async => const SyncFlushReport());
    repo = FinanceOfflineRepositoryImpl(
      dao: FinanceLocalDao(db, const IdGenerator(Uuid())),
      idGenerator: const IdGenerator(Uuid()),
      syncEngine: sync,
      enrolledDeviceId: () async => enrolled,
      now: () => 1000,
    );
    await db.insert('ref_school', {
      'id': 'sch',
      'name': 'École',
      'receipt_book_numbering': 1,
    });
    await ReceiptRangeDao(db).saveRange(
      const ReceiptRange(
        requestId: 'req-1',
        rangeId: 'range-1',
        deviceId: 'dev-1',
        prefix: 'CF-RC-2627-C2-',
        first: 437,
        last: 438,
      ),
      'ay-1',
    );
  });

  tearDown(() => db.close());

  Future<String> collect() async => (await repo.recordPayment(
    const RecordPaymentDraft(
      studentId: 's1',
      academicYearId: 'ay-1',
      paidAt: '2026-09-01T10:00:00Z',
      allocations: [
        AllocationDraft(
          feeCode: 'MINERVAL',
          studentChargeLabel: 'Minerval',
          amountInCents: 3000,
          currency: 'USD',
        ),
      ],
    ),
  )).getOrElse(() => throw StateError('échec'));

  Future<Map<String, dynamic>> pushed(String paymentId) async {
    final entry = (await db.query(
      'outbox',
      where: 'aggregate_id = ?',
      whereArgs: [paymentId],
    )).single;
    return (jsonDecode(entry['payload'] as String)
            as Map<String, dynamic>)['payment']
        as Map<String, dynamic>;
  }

  test('le numéro suivant du carnet, gardé et poussé', () async {
    final first = await collect();
    final second = await collect();
    expect((await pushed(first))['receiptNumber'], 'CF-RC-2627-C2-000437');
    expect((await pushed(second))['receiptNumber'], 'CF-RC-2627-C2-000438');
    final row = await PaymentReceiptLookupDao(db).find(first);
    expect(row.bookNumber, 'CF-RC-2627-C2-000437');
  });

  test('carnet épuisé : numéro provisoire, rien d envoyé', () async {
    await collect();
    await collect();
    final third = await collect();
    expect((await pushed(third)).containsKey('receiptNumber'), isFalse);
  });

  test('école sans carnet : aucun numéro pris', () async {
    await db.update('ref_school', {'receipt_book_numbering': 0});
    final id = await collect();
    expect((await pushed(id)).containsKey('receiptNumber'), isFalse);
    expect(await ReceiptRangeDao(db).available('dev-1', 'ay-1'), 2);
  });

  test(
    'tablette non enregistrée : ses plages ne sont pas les siennes',
    () async {
      enrolled = null;
      final id = await collect();
      expect((await pushed(id)).containsKey('receiptNumber'), isFalse);
    },
  );
}
