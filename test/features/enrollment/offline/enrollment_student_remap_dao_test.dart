import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_student_remap_dao.dart';

import '../../offline_full_db.dart';

/// Rattachement d'un dossier refusé `DUPLICATE_STUDENT` (Inscriptions v1) :
/// tout ce que l'appareil a écrit sous l'élève refusé suit l'élève existant.
void main() {
  late Database db;
  const oldId = 'aaaaaaaa-0000-4000-8000-000000000001';
  const newId = 'bbbbbbbb-0000-4000-8000-000000000002';

  setUp(() async {
    db = await openFullOfflineDb();
    await db.insert('students', {
      'id': oldId,
      'first_name': 'Daniel',
      'last_name': 'Kabongo',
      'gender': 'MALE',
      'date_of_birth': '2013-09-10',
      'sync_status': 'SYNC_ERROR',
      'updated_at': 1,
    });
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': oldId,
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'IN_PROGRESS',
      'academic_year_id': 'ay',
      'enrollment_date': '2026-09-01',
      'sync_status': 'SYNC_ERROR',
      'review_note': '[{"code":"DUPLICATE_STUDENT","studentId":"$newId"}]',
      'updated_at': 1,
    });
    await db.insert('student_parent', {'student_id': oldId, 'parent_id': 'p1'});
    await db.insert('student_charges', {
      'id': 'c1',
      'student_id': oldId,
      'fee_code': 'MINERVAL',
      'label': 'Minerval',
      'expected_amount_in_cents': 10000,
      'currency': 'USD',
    });
    await db.insert('payments', {
      'id': 'pay1',
      'client_uuid': 'pay1',
      'student_id': oldId,
      'paid_at': '2026-09-01T10:00:00Z',
    });
    await db.insert('outbox', {
      'id': 'outbox-enr-e1',
      'aggregate_type': 'ENROLLMENT',
      'aggregate_id': 'e1',
      'operation': 'CREATE',
      'payload':
          '{"student":{"id":"$oldId"},"enrollment":{"studentId":"$oldId"}}',
      'status': 'SYNC_ERROR',
      'attempts': 3,
      'created_at': 1,
    });
    await db.insert('outbox', {
      'id': 'pay-1',
      'aggregate_type': 'PAYMENT',
      'aggregate_id': 'pay1',
      'operation': 'CREATE',
      'payload': '{"studentId":"$oldId","amount":10000}',
      'status': 'PENDING',
      'created_at': 2,
    });
  });
  tearDown(() async => db.close());

  Future<String> payloadOf(String id) async =>
      (await db.query(
            'outbox',
            where: 'id = ?',
            whereArgs: [id],
          )).single['payload']
          as String;

  test('tout suit l\'élève existant et le dossier repart', () async {
    final outcome = await EnrollmentStudentRemapDao(
      db,
    ).remap(enrollmentId: 'e1', toStudentId: newId, nowMs: 9);
    expect(outcome, StudentRemapOutcome.remapped);

    for (final table in [
      'enrollments',
      'student_parent',
      'student_charges',
      'payments',
    ]) {
      final rows = await db.query(table, columns: ['student_id']);
      expect(rows.map((r) => r['student_id']).toSet(), {newId}, reason: table);
    }
    expect(
      await db.query('students', where: 'id = ?', whereArgs: [oldId]),
      isEmpty,
    );
    expect(
      await db.query('students', where: 'id = ?', whereArgs: [newId]),
      hasLength(1),
    );

    expect(await payloadOf('outbox-enr-e1'), isNot(contains(oldId)));
    expect(await payloadOf('pay-1'), contains(newId));

    final entry = (await db.query(
      'outbox',
      where: 'id = ?',
      whereArgs: ['outbox-enr-e1'],
    )).single;
    expect(entry['status'], 'PENDING');
    expect(entry['attempts'], 0);
    final e1 = (await db.query('enrollments')).single;
    expect(e1['sync_status'], 'PENDING_SYNC');
    expect(e1['review_note'], isNull);
  });

  test(
    'l\'élève existant a déjà son dossier de l\'année : rien ne bouge',
    () async {
      await db.insert('enrollments', {
        'id': 'e-existing',
        'student_id': newId,
        'enrollment_type': 'NEW_ENROLLMENT',
        'status': 'COMPLETED',
        'academic_year_id': 'ay',
        'enrollment_date': '2026-08-01',
        'sync_status': 'SYNCED',
        'updated_at': 1,
      });
      final outcome = await EnrollmentStudentRemapDao(
        db,
      ).remap(enrollmentId: 'e1', toStudentId: newId, nowMs: 9);
      expect(outcome, StudentRemapOutcome.targetAlreadyEnrolled);
      expect(await payloadOf('pay-1'), contains(oldId));
    },
  );

  test('une entrée refusée de l\'élève existant reste refusée', () async {
    await db.insert('outbox', {
      'id': 'old-refusal',
      'aggregate_type': 'PAYMENT',
      'aggregate_id': 'payX',
      'operation': 'CREATE',
      'payload': '{"studentId":"$newId"}',
      'status': 'SYNC_ERROR',
      'created_at': 3,
    });
    await EnrollmentStudentRemapDao(
      db,
    ).remap(enrollmentId: 'e1', toStudentId: newId, nowMs: 9);
    final entry = (await db.query(
      'outbox',
      where: 'id = ?',
      whereArgs: ['old-refusal'],
    )).single;
    expect(entry['status'], 'SYNC_ERROR');
  });

  test(
    'le lien tuteur qui arrive cède le drapeau « principal », il reste',
    () async {
      await db.update(
        'student_parent',
        {'primary_guardian': 1},
        where: 'student_id = ?',
        whereArgs: [oldId],
      );
      await db.insert('student_parent', {
        'student_id': newId,
        'parent_id': 'p-existing',
        'primary_guardian': 1,
      });
      await EnrollmentStudentRemapDao(
        db,
      ).remap(enrollmentId: 'e1', toStudentId: newId, nowMs: 9);
      final links = await db.query(
        'student_parent',
        where: 'student_id = ?',
        whereArgs: [newId],
        orderBy: 'parent_id',
      );
      expect(links.map((l) => l['parent_id']), ['p-existing', 'p1']);
      expect(
        links
            .where((l) => l['primary_guardian'] == 1)
            .map((l) => l['parent_id']),
        ['p-existing'],
      );
    },
  );
}
