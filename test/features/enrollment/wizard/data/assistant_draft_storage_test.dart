import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_purge_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';

/// Le stockage du brouillon v2 sur une vraie base : D1 (`''` relu comme
/// absent), l'étape posée à part, et le ménage V5.
void main() {
  late Database db;
  late EnrollmentDraftDao draft;
  late EnrollmentReadDao read;

  setUp(() async {
    db = await openFullOfflineDb();
    draft = EnrollmentDraftDao(db);
    read = EnrollmentReadDao(db);
  });

  tearDown(() => db.close());

  Future<void> seed(String e, String s, String year) async {
    await draft.insertDraftStudent(
      StudentLocalModel(
        id: s,
        firstName: '',
        lastName: 'KABONGO',
        surname: 'MWAMBA',
        gender: '',
        dateOfBirth: '',
        syncStatus: 'DRAFT',
      ),
    );
    await draft.insertDraftEnrollment(
      EnrollmentLocalModel(
        id: e,
        studentId: s,
        enrollmentType: 'NEW_ENROLLMENT',
        status: 'IN_PROGRESS',
        academicYearId: year,
        enrollmentDate: '2026-12-16',
        syncStatus: 'DRAFT',
      ),
      stage: DraftStage.identity,
    );
  }

  test('D1 : nom + post-nom seuls ⇒ sexe non choisi, étape relue', () async {
    await seed('e1', 's1', 'y26');
    await draft.markStage('e1', DraftStage.previousYear, nowMs: 1);
    final detail = await read.getDetail('e1');
    expect(detail!.student.genderUnset, isTrue);
    expect(detail.student.dateOfBirth, '');
    expect(detail.enrollment.draftStage, DraftStage.previousYear);
  });

  test('V5 : seul le brouillon d une autre année part', () async {
    await seed('old', 'sOld', 'y25');
    await seed('cur', 'sCur', 'y26');
    final purged = await EnrollmentDraftPurgeDao(
      db,
    ).purgeDraftsOutsideYear('y26');
    expect(purged, 1);
    expect(await read.getDetail('old'), isNull);
    expect(await read.getDetail('cur'), isNotNull);
    final students = await db.query('students', columns: ['id']);
    expect(students.map((r) => r['id']), ['sCur']);
  });

  test('V5 : un brouillon avec une pièce jointe est gardé', () async {
    await seed('old', 'sOld', 'y25');
    final columns = await db.rawQuery('PRAGMA table_info(student_documents)');
    final row = <String, Object?>{};
    for (final c in columns) {
      if (c['notnull'] == 1 && c['dflt_value'] == null) {
        row[c['name']! as String] = c['type'] == 'INTEGER' ? 0 : 'x';
      }
    }
    row['student_id'] = 'sOld';
    await db.insert('student_documents', row);
    expect(await EnrollmentDraftPurgeDao(db).purgeDraftsOutsideYear('y26'), 0);
    expect(await read.getDetail('old'), isNotNull);
  });

  test('V5 : une correction rouverte (déjà synchronisée) est gardée', () async {
    await seed('old', 'sOld', 'y25');
    await db.update('enrollments', {'synced_at': 1}, where: "id = 'old'");
    expect(await EnrollmentDraftPurgeDao(db).purgeDraftsOutsideYear('y26'), 0);
    expect(await read.getDetail('old'), isNotNull);
  });
}
