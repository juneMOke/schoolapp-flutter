import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/reenrollment_cohort_pull_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/enrollment_outcome_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';

import '../../../offline_full_db.dart';

ReenrollmentBatchLine _line(String student) => ReenrollmentBatchLine(
  enrollmentId: 'enr-$student',
  studentId: student,
  academicYearId: 'ay-n',
  schoolLevelGroupId: 'grp',
  schoolLevelId: 'lvl-6',
  enrollmentDate: '2026-09-05',
);

void main() {
  late Database db;
  late ReenrollmentBatchDao dao;
  var batch = 0;

  setUp(() async {
    db = await openFullOfflineDb();
    dao = ReenrollmentBatchDao(db);
    batch = 0;
  });
  tearDown(() async => db.close());

  Future<List<ReenrollmentBatchLine>> enqueue(List<ReenrollmentBatchLine> l) =>
      dao.enqueue(
        l,
        newBatchId: () => 'b${++batch}',
        targetAcademicYearId: 'ay-n',
        schoolId: 'sch',
        authorId: 'u1',
        nowMs: 1,
      );

  test('un lot = une entrée d\'outbox et ses lignes en attente', () async {
    await enqueue([_line('s1'), _line('s2')]);
    final entries = await OutboxDao(db).pendingAll();
    expect(entries, hasLength(1));
    final payload = jsonDecode(entries.single.payload) as Map;
    expect(payload['targetAcademicYearId'], 'ay-n');
    expect((payload['lines'] as List), hasLength(2));
    final lines = await dao.linesOfStudents([
      's1',
      's2',
    ], academicYearId: 'ay-n');
    expect(lines.values.map((l) => l.status).toSet(), {
      ReenrollmentBatchStatus.pending,
    });
  });

  test('double appui : rien de plus ne part', () async {
    await enqueue([_line('s1')]);
    final again = await enqueue([_line('s1')]);
    expect(again, isEmpty);
    expect(await OutboxDao(db).pendingAll(), hasLength(1));
  });

  test('au-delà de 100 lignes, plusieurs entrées', () async {
    await enqueue([for (var i = 0; i < 230; i++) _line('s$i')]);
    final entries = await OutboxDao(db).pendingAll();
    expect(entries, hasLength(3));
    final sizes = [
      for (final e in entries)
        ((jsonDecode(e.payload) as Map)['lines'] as List).length,
    ]..sort();
    expect(sizes, [30, 100, 100]);
  });

  test('résultats par ligne ; une ligne refusée se renvoie', () async {
    await enqueue([_line('s1'), _line('s2')]);
    await dao.applyResults(const [
      ReenrollmentBatchResult(
        enrollmentId: 'enr-s1',
        status: ReenrollmentBatchStatus.applied,
      ),
      ReenrollmentBatchResult(
        enrollmentId: 'enr-s2',
        status: ReenrollmentBatchStatus.rejected,
        code: 'ADJOURNED',
      ),
    ]);
    final lines = await dao.linesOfStudents([
      's1',
      's2',
    ], academicYearId: 'ay-n');
    expect(lines['s1']!.status, ReenrollmentBatchStatus.applied);
    expect(lines['s2']!.code, 'ADJOURNED');
    final resent = await enqueue([_line('s1'), _line('s2')]);
    expect(resent.map((l) => l.studentId), ['s2']);
  });

  test(
    'refus du lot entier : les lignes en attente passent refusées',
    () async {
      await enqueue([_line('s1')]);
      await dao.rejectBatch('b1', '422');
      final lines = await dao.linesOfStudents(['s1'], academicYearId: 'ay-n');
      expect(lines['s1']!.status, ReenrollmentBatchStatus.rejected);
    },
  );

  group('issue N-1 (ajourné)', () {
    Future<void> seedCohort({String? outcome}) =>
        EnrollmentSeedDao(db).replaceReenrollmentCohort([
          ReenrollmentCandidateDto.fromJson({
            'studentId': 's1',
            'matriculationNumber': 'M1',
            'lastName': 'Kabamba',
            'gender': 'MALE',
            'dateOfBirth': '2014-01-01',
            'previousEnrollmentId': 'prev-1',
            'outcome': ?outcome,
          }),
        ], syncedAt: 1);

    test('le geste en attente prime sur la cohorte, puis s\'efface', () async {
      await seedCohort();
      final outcomes = EnrollmentOutcomeDao(db);
      await outcomes.record(
        const [
          EnrollmentOutcomeGesture(
            previousEnrollmentId: 'prev-1',
            studentId: 's1',
            outcome: 'ADJOURNED',
          ),
        ],
        entryId: 'g1',
        schoolId: 'sch',
        authorId: 'u1',
        recordedAt: '2026-09-01T10:00:00.000Z',
        nowMs: 1,
      );
      final seed = EnrollmentSeedDao(db);
      expect(
        (await seed.findReenrollmentCandidateByStudentId('s1'))!.adjourned,
        isTrue,
      );

      final payload =
          jsonDecode((await OutboxDao(db).pendingAll()).single.payload) as Map;
      await outcomes.settle(
        (payload['lines'] as List).cast<Map<String, dynamic>>(),
        {'prev-1': 'APPLIED'},
      );
      final after = await seed.findReenrollmentCandidateByStudentId('s1');
      expect(after!.adjourned, isTrue);
      expect(await db.query(EnrollmentOutcomeDao.table), isEmpty);
    });

    test('« Lever » (NONE) efface l\'ajournement tiré', () async {
      await seedCohort(outcome: 'ADJOURNED');
      await EnrollmentOutcomeDao(db).record(
        const [
          EnrollmentOutcomeGesture(
            previousEnrollmentId: 'prev-1',
            studentId: 's1',
            outcome: 'NONE',
          ),
        ],
        entryId: 'g1',
        schoolId: 'sch',
        authorId: null,
        recordedAt: '2026-09-01T10:00:00.000Z',
        nowMs: 1,
      );
      final c = await EnrollmentSeedDao(
        db,
      ).findReenrollmentCandidateByStudentId('s1');
      expect(c!.adjourned, isFalse);
      expect(c.outcome, isNull);
    });
  });
}
