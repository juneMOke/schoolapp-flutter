import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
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

  test('Q21 : une autre identité efface « pas le même élève »', () async {
    Future<Object?> flag() async => (await db.query(
      'enrollments',
      columns: ['confirmed_not_duplicate'],
      where: "id = 'e1'",
    )).single['confirmed_not_duplicate'];
    StudentLocalModel student(String lastName) => StudentLocalModel(
      id: 's1',
      firstName: '',
      lastName: lastName,
      surname: 'MWAMBA',
      gender: 'MALE',
      dateOfBirth: '',
      syncStatus: 'DRAFT',
    );
    await seed('e1', 's1', 'y26');
    await draft.markNotDuplicate('e1');
    await draft.insertDraftStudent(student('KABONGO'));
    expect(await flag(), 1);
    await draft.insertDraftStudent(student('KABONGA'));
    expect(await flag(), 0);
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

  group('R5 / R8 : l élève provisoire part après le rattachement', () {
    Future<void> addFile(String table, Map<String, Object?> fixed) async {
      final columns = await db.rawQuery('PRAGMA table_info($table)');
      final row = <String, Object?>{};
      for (final c in columns) {
        if (c['notnull'] == 1 && c['dflt_value'] == null) {
          row[c['name']! as String] = c['type'] == 'INTEGER' ? 0 : 'x';
        }
      }
      row.addAll(fixed);
      await db.insert(table, row);
    }

    Future<void> link(String student, String parent) async {
      await addFile('parents', {'id': parent});
      await db.insert('student_parent', {
        'student_id': student,
        'parent_id': parent,
      });
    }

    test('REACTIVATE : le brouillon neuf et son élève partent', () async {
      await seed('e1', 's1', 'y26');
      final outcome = await EnrollmentDraftPurgeDao(db).discardAttachedDraft(
        enrollmentId: 'e1',
        draftStudentId: 's1',
        attachedStudentId: 'old',
      );
      expect(outcome.discarded, isTrue);
      expect(outcome.droppedFiles, isFalse);
      expect(await read.getDetail('e1'), isNull);
      expect(await db.query('students', where: "id = 's1'"), isEmpty);
    });

    test('REENROLL : l inscription passée au dossier reste', () async {
      await seed('e1', 's1', 'y26');
      await db.update('enrollments', {'student_id': 'old'}, where: "id = 'e1'");
      await EnrollmentDraftPurgeDao(
        db,
      ).discardAttachedDraft(draftStudentId: 's1', attachedStudentId: 'old');
      expect(await db.query('students', where: "id = 's1'"), isEmpty);
      expect(await db.query('enrollments', where: "id = 'e1'"), hasLength(1));
    });

    test(
      'photo et pièces partent avec leurs envois ; tuteurs suivent',
      () async {
        await seed('e1', 's1', 'y26');
        await db.update('enrollments', {
          'student_id': 'old',
        }, where: "id = 'e1'");
        await addFile('student_documents', {'id': 'd1', 'student_id': 's1'});
        await OutboxDao(db).enqueue(
          OutboxEntry(
            id: 'STUDENT_DOCUMENT:d1',
            aggregateType: 'STUDENT_DOCUMENT',
            aggregateId: 's1',
            operation: OutboxOperation.upsert,
            payload: jsonEncode({'id': 'd1'}),
            schoolId: 'sch',
            createdAt: 1,
          ),
        );
        await link('s1', 'p1');
        final outcome = await EnrollmentDraftPurgeDao(
          db,
        ).discardAttachedDraft(draftStudentId: 's1', attachedStudentId: 'old');
        expect(outcome.droppedFiles, isTrue);
        expect(outcome.documentIds, ['d1']);
        expect(await db.query('student_documents'), isEmpty);
        expect(await OutboxDao(db).pendingCount(), 0);
        expect(await db.query('students', where: "id = 's1'"), isEmpty);
        final links = await db.query('student_parent');
        expect(links.single['student_id'], 'old');
      },
    );

    test('le dossier qui a déjà ses tuteurs les garde', () async {
      await seed('e1', 's1', 'y26');
      await db.update('enrollments', {'student_id': 'old'}, where: "id = 'e1'");
      await link('old', 'pOld');
      await link('s1', 'p1');
      await EnrollmentDraftPurgeDao(
        db,
      ).discardAttachedDraft(draftStudentId: 's1', attachedStudentId: 'old');
      final links = await db.query('student_parent');
      expect(links.single['parent_id'], 'pOld');
    });

    test('un élève déjà synchronisé n est jamais effacé', () async {
      await seed('e1', 's1', 'y26');
      await db.update('students', {'synced_at': 1}, where: "id = 's1'");
      final outcome = await EnrollmentDraftPurgeDao(db).discardAttachedDraft(
        enrollmentId: 'e1',
        draftStudentId: 's1',
        attachedStudentId: 'old',
      );
      expect(outcome.discarded, isFalse);
      expect(await db.query('students', where: "id = 's1'"), hasLength(1));
    });
  });

  group('R15 / R18 : la secrétaire supprime un brouillon', () {
    Future<void> addDocument(String id, String student) async {
      final columns = await db.rawQuery('PRAGMA table_info(student_documents)');
      final row = <String, Object?>{};
      for (final c in columns) {
        if (c['notnull'] == 1 && c['dflt_value'] == null) {
          row[c['name']! as String] = c['type'] == 'INTEGER' ? 0 : 'x';
        }
      }
      row['id'] = id;
      row['student_id'] = student;
      await db.insert('student_documents', row);
      await OutboxDao(db).enqueue(
        OutboxEntry(
          id: 'STUDENT_DOCUMENT:$id',
          aggregateType: 'STUDENT_DOCUMENT',
          aggregateId: student,
          operation: OutboxOperation.upsert,
          payload: jsonEncode({'id': id}),
          schoolId: 'sch',
          createdAt: 1,
        ),
      );
    }

    test('la saisie part avec ses pièces et leurs envois en file', () async {
      await seed('e1', 's1', 'y26');
      await addDocument('d1', 's1');
      final outcome = await EnrollmentDraftPurgeDao(db).discardDraft('e1');
      expect(outcome.discarded, isTrue);
      expect(outcome.documentIds, ['d1']);
      expect(await read.getDetail('e1'), isNull);
      expect(await db.query('students'), isEmpty);
      expect(await db.query('student_documents'), isEmpty);
      expect(await OutboxDao(db).pendingCount(), 0);
    });

    test(
      'un dossier refusé puis rouvert part avec son envoi et sa fiche',
      () async {
        await seed('e1', 's1', 'y26');
        await OutboxDao(db).enqueue(
          OutboxEntry(
            id: EnrollmentDraftDao.aggregateEntryId('e1'),
            aggregateType: 'ENROLLMENT',
            aggregateId: 'e1',
            operation: OutboxOperation.upsert,
            payload: jsonEncode({'id': 'e1'}),
            schoolId: 'sch',
            createdAt: 1,
          ),
        );
        await db.insert('generated_documents', {
          'id': 'g1',
          'doc_domain': 'ENROLLMENT',
          'enrollment_id': 'e1',
          'doc_type': 'FI',
          'number': 'P-1',
        });
        final outcome = await EnrollmentDraftPurgeDao(db).discardDraft('e1');
        expect(outcome.discarded, isTrue);
        expect(await OutboxDao(db).pendingCount(), 0);
        expect(await db.query('generated_documents'), isEmpty);
      },
    );

    test(
      'une correction rouverte (synchronisée) n est jamais effacée',
      () async {
        await seed('e1', 's1', 'y26');
        await db.update('enrollments', {'synced_at': 1}, where: "id = 'e1'");
        final outcome = await EnrollmentDraftPurgeDao(db).discardDraft('e1');
        expect(outcome.discarded, isFalse);
        expect(await read.getDetail('e1'), isNotNull);
      },
    );

    test('un élève qui a une autre inscription garde ses pièces', () async {
      await seed('e1', 's1', 'y26');
      await seed('e0', 's1', 'y25');
      await addDocument('d1', 's1');
      final outcome = await EnrollmentDraftPurgeDao(db).discardDraft('e1');
      expect(outcome.discarded, isTrue);
      expect(outcome.documentIds, isEmpty);
      expect(await db.query('student_documents'), hasLength(1));
      expect(await read.getDetail('e0'), isNotNull);
    });
  });
}
