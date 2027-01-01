import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';

import '../../offline_full_db.dart';

/// L'étape et le début d'un brouillon (Première inscription v2, F1) : la
/// liste affiche « Brouillon · étape n/8 · commencé hier », et « Reprendre »
/// rouvre l'étape qui suit la dernière enregistrée.
void main() {
  late Database db;
  late EnrollmentDraftDao drafts;

  setUp(() async {
    db = await openFullOfflineDb();
    drafts = EnrollmentDraftDao(db);
  });
  tearDown(() async => db.close());

  const student = StudentLocalModel(
    id: 's1',
    firstName: 'Amina',
    lastName: 'Moke',
    gender: 'FEMALE',
    dateOfBirth: '2015-04-02',
    updatedAt: 100,
  );

  EnrollmentLocalModel enrollment({int at = 100}) => EnrollmentLocalModel(
    id: 'e1',
    studentId: 's1',
    enrollmentType: 'NEW_ENROLLMENT',
    status: 'IN_PROGRESS',
    academicYearId: 'ay-2026',
    enrollmentDate: '2026-09-05',
    updatedAt: at,
  );

  Future<Map<String, Object?>> row() async => (await db.query(
    'enrollments',
    columns: ['draft_stage', 'draft_started_at', 'sync_status'],
    where: 'id = ?',
    whereArgs: ['e1'],
  )).single;

  Future<void> startDraft({int at = 100}) async {
    await drafts.insertDraftStudent(student);
    await drafts.insertDraftEnrollment(
      enrollment(at: at),
      stage: DraftStage.identity,
    );
  }

  test('l’identité pose l’étape et le début', () async {
    await startDraft(at: 1000);

    expect(await row(), containsPair('draft_stage', 'IDENTITY'));
    expect(await row(), containsPair('draft_started_at', 1000));
  });

  test('chaque étape suivante avance l’étape sans déplacer le début', () async {
    await startDraft(at: 1000);

    await drafts.updateDraftStudentColumns(
      's1',
      {'city': 'Kinshasa'},
      nowMs: 2000,
      stage: DraftStage.address,
    );
    expect(await row(), containsPair('draft_stage', 'ADDRESS'));

    await drafts.updateDraftEnrollmentColumns(
      'e1',
      {'school_level_id': 'lvl-1'},
      nowMs: 3000,
      stage: DraftStage.target,
    );
    expect(await row(), containsPair('draft_stage', 'TARGET'));

    await drafts.replaceDraftParents(
      's1',
      const [],
      nowMs: 4000,
      stage: DraftStage.guardians,
    );
    expect(await row(), containsPair('draft_stage', 'GUARDIANS'));
    expect(await row(), containsPair('draft_started_at', 1000));
  });

  test('un dossier confirmé n’a plus d’étape qui bouge', () async {
    await startDraft(at: 1000);
    await drafts.finalizeDraft('e1', emitDocument: false, nowMs: 2000);

    await drafts.updateDraftEnrollmentColumns(
      'e1',
      {'school_level_id': 'lvl-1'},
      nowMs: 3000,
      stage: DraftStage.target,
    );

    expect(await row(), containsPair('draft_stage', 'IDENTITY'));
  });

  test('une correction rouverte repart de zéro, à son instant', () async {
    await startDraft(at: 1000);
    await drafts.finalizeDraft('e1', emitDocument: false, nowMs: 2000);
    await db.update('enrollments', {'sync_status': 'SYNCED'});

    await drafts.updateDraftEnrollmentColumns(
      'e1',
      {'school_level_id': 'lvl-1'},
      nowMs: 5000,
      reopenEnrollmentId: 'e1',
      stage: DraftStage.target,
    );

    expect(await row(), containsPair('sync_status', 'DRAFT'));
    expect(await row(), containsPair('draft_stage', 'TARGET'));
    expect(await row(), containsPair('draft_started_at', 5000));
  });

  test('un re-seed (reprise RE/PRE) garde l’étape et le début', () async {
    await drafts.seedDraft(
      student: student,
      enrollment: enrollment(),
      parents: const [],
      nowMs: 1000,
    );
    await drafts.updateDraftStudentColumns(
      's1',
      {'city': 'Kinshasa'},
      nowMs: 2000,
      stage: DraftStage.address,
    );

    await drafts.seedDraft(
      student: student,
      enrollment: enrollment(),
      parents: const [],
      nowMs: 9000,
    );

    expect(await row(), containsPair('draft_stage', 'ADDRESS'));
    expect(await row(), containsPair('draft_started_at', 1000));
  });

  test('DraftStage se relit depuis sa valeur stockée', () {
    for (final stage in DraftStage.values) {
      expect(DraftStage.fromWire(stage.wire), stage);
    }
    expect(DraftStage.fromWire(null), isNull);
    expect(DraftStage.fromWire('INCONNU'), isNull);
  });
}
