import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/cashier/data/cashier_read_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

/// La liste de l'Encaissement v2 (R2) : payé et reste par devise, versements
/// pas encore envoyés compris, plancher par créance.
void main() {
  late Database db;
  late CashierReadDao dao;

  setUp(() async {
    db = await openFullOfflineDb();
    dao = CashierReadDao(db);
  });
  tearDown(() async => db.close());

  Future<void> enrolled(
    String studentId, {
    String status = 'COMPLETED',
    String sync = 'SYNCED',
    String year = 'ay-2026',
    String? annual,
  }) async {
    await db.insert('students', {
      'id': studentId,
      'first_name': 'Josué',
      'last_name': 'BANZA',
      'surname': 'KASONGO',
      'gender': 'MALE',
      'date_of_birth': '2019-03-01',
      'matriculation_number': 'CL-$studentId',
    });
    await db.insert('enrollments', {
      'id': 'e-$studentId',
      'student_id': studentId,
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': status,
      'academic_year_id': year,
      'enrollment_date': '2026-09-01',
      'sync_status': sync,
      'annual_matriculation_number': annual,
    });
  }

  Future<void> charge(
    String id,
    String studentId, {
    required int expected,
    int paid = 0,
    String currency = 'USD',
    String status = 'DUE',
  }) => db.insert('student_charges', {
    'id': id,
    'student_id': studentId,
    'academic_year_id': 'ay-2026',
    'fee_code': 'TUITION',
    'label': 'Scolarité',
    'expected_amount_in_cents': expected,
    'amount_paid_in_cents': paid,
    'currency': currency,
    'status': status,
  });

  Future<void> localPayment(
    String chargeId,
    String studentId,
    int cents,
  ) async {
    await db.insert('payments', {
      'id': 'p-$chargeId',
      'client_uuid': 'p-$chargeId',
      'student_id': studentId,
      'paid_at': '2026-09-05T10:00:00Z',
      'sync_status': 'PENDING_SYNC',
    });
    await db.insert('payment_allocations', {
      'id': 'a-$chargeId',
      'client_uuid': 'a-$chargeId',
      'payment_id': 'p-$chargeId',
      'student_charge_id': chargeId,
      'fee_code': 'TUITION',
      'student_charge_label': 'Scolarité',
      'amount_in_cents': cents,
      'currency': 'USD',
    });
  }

  test('payé et reste par devise, matricule annuel d’abord', () async {
    await enrolled('s1', annual: 'GO-26-0114');
    await charge('c1', 's1', expected: 8000, paid: 2000);
    await charge('c2', 's1', expected: 8500000, paid: 8500000, currency: 'CDF');

    final [row] = await dao.studentsOf('ay-2026');
    expect(row.matricule, 'GO-26-0114');
    expect(row.paid.amountIn('USD'), Money.parse(2000, 'USD'));
    expect(row.paid.amountIn('CDF'), Money.parse(8500000, 'CDF'));
    expect(row.remaining.amountIn('USD'), Money.parse(6000, 'USD'));
    expect(row.remaining.amountIn('CDF'), Money.parse(0, 'CDF'));
    expect(row.nothingToPay, isFalse);
  });

  test('un trop-perçu sur une tranche ne couvre pas l’autre', () async {
    await enrolled('s1');
    await charge('c1', 's1', expected: 7000, paid: 8000);
    await charge('c2', 's1', expected: 8000);

    final [row] = await dao.studentsOf('ay-2026');
    expect(row.remaining.amountIn('USD'), Money.parse(8000, 'USD'));
    expect(row.matricule, 'CL-s1');
  });

  test('un versement pas encore envoyé compte déjà', () async {
    await enrolled('s1');
    await charge('c1', 's1', expected: 8000);
    await localPayment('c1', 's1', 8000);

    final [row] = await dao.studentsOf('ay-2026');
    expect(row.paid.amountIn('USD'), Money.parse(8000, 'USD'));
    expect(row.nothingToPay, isTrue);
  });

  test('une créance annulée ne compte pas', () async {
    await enrolled('s1');
    await charge('c1', 's1', expected: 8000, status: 'CANCELLED');

    final [row] = await dao.studentsOf('ay-2026');
    expect(row.remaining.isEmpty, isTrue);
    expect(row.nothingToPay, isTrue);
  });

  test(
    'brouillons, annulées, pré-inscriptions et autres années : hors liste',
    () async {
      await enrolled('draft', sync: 'DRAFT');
      await enrolled('cancelled', status: 'CANCELLED');
      await enrolled('pre', status: 'PRE_REGISTERED');
      await enrolled('old', year: 'ay-2025');
      await enrolled('ok');

      final rows = await dao.studentsOf('ay-2026');
      expect(rows.map((r) => r.studentId), ['ok']);
    },
  );

  test('désactivé : listé et marqué', () async {
    await enrolled('s1');
    await db.insert('enrollment_suspensions', {
      'id': 'sus-1',
      'school_id': 'school',
      'enrollment_id': 'e-s1',
      'student_id': 's1',
      'academic_year_id': 'ay-2026',
      'suspended_at': '2026-09-03T10:00:00Z',
      'updated_at': 0,
    });

    final [row] = await dao.studentsOf('ay-2026');
    expect(row.suspended, isTrue);
  });
}
