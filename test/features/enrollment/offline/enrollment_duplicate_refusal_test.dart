import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/student_remap_repository_impl.dart';

import '../../offline_full_db.dart';

/// Refus `DUPLICATE_STUDENT` : la note garde les élèves reconnus, que le
/// dossier pourra rejoindre.
void main() {
  late Database db;
  setUp(() async {
    db = await openFullOfflineDb();
    await db.insert('students', {
      'id': 's-old',
      'first_name': 'D',
      'last_name': 'K',
      'gender': 'MALE',
      'date_of_birth': '2013-01-01',
      'updated_at': 1,
    });
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 's-old',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'IN_PROGRESS',
      'academic_year_id': 'ay',
      'enrollment_date': '2026-09-01',
      'sync_status': 'PENDING_SYNC',
      'updated_at': 1,
    });
  });
  tearDown(() async => db.close());

  test('le refus garde les élèves reconnus ; le dépôt les relit', () async {
    await EnrollmentAckDao(
      db,
    ).markDuplicateStudent('e1', 'DUPLICATE_STUDENT', const [
      ReviewNoteItem(
        ReviewNoteItem.duplicateStudent,
        studentId: 's-new',
        matriculationNumber: 'CF-1',
      ),
    ], nowMs: 2);
    final row = (await db.query('enrollments')).single;
    expect(row['sync_status'], 'SYNC_ERROR');
    final matches = (await StudentRemapRepositoryImpl(
      db,
    ).duplicateMatchesOf('e1')).getOrElse(() => const []);
    expect(matches.single.studentId, 's-new');
    expect(matches.single.matriculationNumber, 'CF-1');
  });
}
