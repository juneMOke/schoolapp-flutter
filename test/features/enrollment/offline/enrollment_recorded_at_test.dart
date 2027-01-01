import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reconciliation_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_aggregate_request.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_outbox_payload.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_snapshot_pull_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';

import '../../offline_full_db.dart';

/// L'instant du guichet (TDB Inscriptions v2, contrat §1) : c'est lui qui
/// range une inscription dans la tranche horaire du rythme. Le serveur ne
/// connaît sinon que l'heure de **réception** — une tablette qui synchronise le
/// soir verserait sa journée entière dans la tranche de 18h.
///
/// Trois garanties : l'instant est celui de la **confirmation** (pas de la
/// création du brouillon), il n'est **jamais déplacé** une fois posé, et une
/// réponse muette du serveur ne l'**efface** pas.
void main() {
  late Database db;
  late EnrollmentDraftDao drafts;

  // 2026-09-05T13:40:00Z — 14h40 à Kinshasa.
  const confirmedMs = 1788615600000;
  final confirmedIso = DateTime.fromMillisecondsSinceEpoch(
    confirmedMs,
    isUtc: true,
  ).toIso8601String();

  setUp(() async {
    db = await openFullOfflineDb();
    drafts = EnrollmentDraftDao(db);
  });
  tearDown(() async => db.close());

  StudentLocalModel student() => const StudentLocalModel(
    id: 's1',
    firstName: 'Amina',
    lastName: 'Moke',
    surname: 'Junior',
    gender: 'FEMALE',
    dateOfBirth: '2015-04-02',
    birthPlace: 'Kinshasa',
    nationality: 'CD',
    updatedAt: 100,
  );

  EnrollmentLocalModel draft({String? recordedAt}) => EnrollmentLocalModel(
    id: 'e1',
    studentId: 's1',
    enrollmentType: 'NEW_ENROLLMENT',
    status: 'IN_PROGRESS',
    academicYearId: 'ay-2026',
    schoolLevelId: 'lvl-1',
    enrollmentDate: '2026-09-05',
    updatedAt: 100,
    recordedAt: recordedAt,
  );

  Future<Map<String, dynamic>> pushedEnrollment() async {
    final payload = (await OutboxDao(db).pendingAll()).single.payload;
    final command = EnrollmentCommand.fromJson(
      jsonDecode(payload) as Map<String, dynamic>,
    );
    return EnrollmentAggregateRequest(command).toJson()['enrollment']
        as Map<String, dynamic>;
  }

  Future<String?> storedRecordedAt() async =>
      (await db.query(
            'enrollments',
            columns: ['recorded_at'],
            where: 'id = ?',
            whereArgs: ['e1'],
          )).single['recorded_at']
          as String?;

  group('confirmation au guichet', () {
    test(
      'le brouillon reste sans heure tant qu’il n’est pas confirmé',
      () async {
        await drafts.insertDraftStudent(student());
        await drafts.insertDraftEnrollment(draft());

        expect(await storedRecordedAt(), isNull);
      },
    );

    test(
      'la confirmation pose son instant, en base et dans l’agrégat',
      () async {
        await drafts.insertDraftStudent(student());
        await drafts.insertDraftEnrollment(draft());

        await drafts.finalizeDraft(
          'e1',
          emitDocument: false,
          nowMs: confirmedMs,
        );

        expect(await storedRecordedAt(), confirmedIso);
        expect((await pushedEnrollment())['recordedAt'], confirmedIso);
      },
    );

    test(
      'un instant déjà posé (dossier rouvert) n’est jamais déplacé',
      () async {
        const first = '2026-09-05T07:15:00.000Z';
        await drafts.insertDraftStudent(student());
        await drafts.insertDraftEnrollment(draft(recordedAt: first));

        await drafts.finalizeDraft(
          'e1',
          emitDocument: false,
          nowMs: confirmedMs,
        );

        expect(await storedRecordedAt(), first);
        expect((await pushedEnrollment())['recordedAt'], first);
      },
    );

    test('un payload d’avant le champ se relit sans heure, sans lever', () {
      final payload = EnrollmentPayload.fromJson(const {
        'id': 'e1',
        'enrollmentType': 'NEW_ENROLLMENT',
        'status': 'IN_PROGRESS',
        'academicYearId': 'ay-2026',
        'enrollmentDate': '2026-09-05',
      });

      expect(payload.recordedAt, isNull);
      expect(payload.toJson().containsKey('recordedAt'), isFalse);
    });
  });

  group('réception depuis le serveur', () {
    EnrollmentAggregateSnapshotDto snapshot({
      String? recordedAt,
      required String serverUpdatedAt,
    }) => EnrollmentAggregateSnapshotDto(
      enrollment: EnrollmentSnapshotDto(
        id: 'e1',
        studentId: 's1',
        academicYearId: 'ay-2026',
        status: 'CONFIRMED',
        enrollmentType: 'NEW_ENROLLMENT',
        enrollmentCode: 'INS-1',
        enrollmentDate: '2026-09-05',
        firstName: 'Amina',
        lastName: 'Moke',
        surname: 'Junior',
        dateOfBirth: '2015-04-02',
        gender: 'FEMALE',
        recordedAt: recordedAt,
      ),
      student: const StudentSnapshotDto(
        id: 's1',
        firstName: 'Amina',
        lastName: 'Moke',
        surname: 'Junior',
        gender: 'FEMALE',
        dateOfBirth: '2015-04-02',
      ),
      parents: const [],
      serverUpdatedAt: serverUpdatedAt,
    );

    test('l’instant retenu par le serveur descend', () async {
      await EnrollmentReconciliationDao(db).upsertEnrollmentSnapshots([
        snapshot(
          recordedAt: '2026-09-05T13:40:00Z',
          serverUpdatedAt: '2026-09-05T14:00:00Z',
        ),
      ], syncedAt: 1);

      expect(await storedRecordedAt(), '2026-09-05T13:40:00Z');
    });

    test('un agrégat muet n’efface pas l’instant déjà connu', () async {
      final reconciliation = EnrollmentReconciliationDao(db);
      await reconciliation.upsertEnrollmentSnapshots([
        snapshot(
          recordedAt: '2026-09-05T13:40:00Z',
          serverUpdatedAt: '2026-09-05T14:00:00Z',
        ),
      ], syncedAt: 1);

      final applied = await reconciliation.upsertEnrollmentSnapshots([
        snapshot(serverUpdatedAt: '2026-09-06T08:00:00Z'),
      ], syncedAt: 2);

      expect(applied, 1, reason: 'l’agrégat plus récent a bien été écrit');
      expect(await storedRecordedAt(), '2026-09-05T13:40:00Z');
    });

    test('le champ se lit dans le JSON du flux', () {
      final dto = EnrollmentSnapshotDto.fromJson(const {
        'id': 'e1',
        'studentId': 's1',
        'academicYearId': 'ay-2026',
        'status': 'CONFIRMED',
        'enrollmentType': 'NEW_ENROLLMENT',
        'enrollmentCode': 'INS-1',
        'enrollmentDate': '2026-09-05',
        'lastName': 'Moke',
        'dateOfBirth': '2015-04-02',
        'gender': 'FEMALE',
        'recordedAt': '2026-09-05T13:40:00Z',
      });

      expect(dto.recordedAt, '2026-09-05T13:40:00Z');
    });
  });

  test(
    'chaque ligne d’un lot de réinscription porte l’instant du lot',
    () async {
      ReenrollmentBatchLine line(String student) => ReenrollmentBatchLine(
        enrollmentId: 'enr-$student',
        studentId: student,
        academicYearId: 'ay-n',
        schoolLevelGroupId: 'grp',
        schoolLevelId: 'lvl-6',
        enrollmentDate: '2026-09-05',
      );

      await ReenrollmentBatchDao(db).enqueue(
        [line('s1'), line('s2')],
        newBatchId: () => 'b1',
        targetAcademicYearId: 'ay-n',
        schoolId: 'sch',
        authorId: 'u1',
        nowMs: confirmedMs,
      );

      final payload =
          jsonDecode((await OutboxDao(db).pendingAll()).single.payload) as Map;
      expect(
        [for (final l in payload['lines'] as List) (l as Map)['recordedAt']],
        [confirmedIso, confirmedIso],
      );
    },
  );
}
