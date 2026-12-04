import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/finance_payment_ack_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_anomaly_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_push_response_models.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_anomaly.dart';

import '../../offline_full_db.dart';

/// FAC-01 — le serveur refuse un numéro du carnet : encaissé quand même,
/// scellé sous un numéro serveur, et la direction est prévenue.
void main() {
  late Database db;

  setUp(() async {
    db = await openFullOfflineDb();
    await db.insert('payments', {
      'id': 'p-1',
      'client_uuid': 'p-1',
      'student_id': 's-1',
      'academic_year_id': 'y-1',
      'paid_at': '2026-08-04T14:07:00.000',
      'cashier_first_name': 'Jean',
      'cashier_last_name': 'Kabeya',
      'device_id': 'dev-1',
      'receipt_number_sent': 'CF-RC-2627-C2-000437',
      'sync_status': 'PENDING_SYNC',
      'updated_at': 0,
    });
  });

  tearDown(() => db.close());

  PaymentAggregateResponse ack(Map<String, dynamic>? conflict) =>
      PaymentAggregateResponse.fromJson({
        'payment': {'id': 'p-1', 'receiptId': 'r-1'},
        'documents': [
          {
            'type': 'PAYMENT_RECEIPT',
            'documentNumber': 'CF-RC-2627-000901',
            'status': 'DEFINITIVE',
          },
        ],
        'receiptNumberConflict': conflict,
      });

  test('accepté : aucune alerte', () async {
    await FinancePaymentAckDao(db).applyPaymentAck(ack(null), nowMs: 1);
    expect(await PaymentAnomalyDao(db).openCount(), 0);
  });

  test(
    'refusé : une alerte qui dit le numéro du ticket et celui du reçu',
    () async {
      final signal = {'sent': 'CF-RC-2627-C2-000437', 'reason': 'VOIDED'};
      await FinancePaymentAckDao(db).applyPaymentAck(ack(signal), nowMs: 1);
      // Rejeu de l'accusé : même signal, aucune seconde alerte.
      await FinancePaymentAckDao(db).applyPaymentAck(ack(signal), nowMs: 2);
      final open = await PaymentAnomalyDao(db).openAnomalies();
      expect(open, hasLength(1));
      final anomaly = open.single;
      expect(anomaly.kind, PaymentAnomalyKind.receiptNumberConflict);
      expect(anomaly.bookConflict, (
        reason: 'VOIDED',
        sent: 'CF-RC-2627-C2-000437',
        sealed: 'CF-RC-2627-000901',
      ));
      expect(anomaly.cashierFullName, 'Jean Kabeya');
    },
  );

  test('signal illisible : ignoré, jamais un échec d accusé', () async {
    await FinancePaymentAckDao(
      db,
    ).applyPaymentAck(ack({'reason': 'VOIDED'}), nowMs: 1);
    expect(await PaymentAnomalyDao(db).openCount(), 0);
  });
}
