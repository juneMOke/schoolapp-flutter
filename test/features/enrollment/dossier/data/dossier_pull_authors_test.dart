import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_wire.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/local/dossier_event_dao.dart';
import 'package:school_app_flutter/features/enrollment/dossier/data/sync/dossier_event_dto.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_reconciliation_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_delta_pull_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_snapshot_pull_models.dart';
import 'package:school_app_flutter/features/enrollment_suspension/data/sync/suspension_period_dto.dart';
import 'package:school_app_flutter/features/student_photo/data/sync/student_photo_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../../offline_full_db.dart';

/// Dossier v2, descente : première scolarisation, auteurs `{id, name}`
/// (contrat §2.1, §2.5, §2.6, §2.8) et journal du dossier (§2.4).
void main() {
  late Database db;

  setUp(() async => db = await openFullOfflineDb());
  tearDown(() => db.close());

  Map<String, dynamic> snapshotJson({
    Object? firstSchooling,
    Object? confirmedBy,
    String serverUpdatedAt = '2026-09-05T14:00:00Z',
  }) => {
    'enrollment': {
      'id': 'e1',
      'studentId': 's1',
      'academicYearId': 'ay-1',
      'status': 'COMPLETED',
      'enrollmentType': 'NEW_ENROLLMENT',
      'enrollmentCode': 'INS-1',
      'enrollmentDate': '2026-09-05',
      'lastName': 'Moke',
      'dateOfBirth': '2015-04-02',
      'gender': 'FEMALE',
      'firstSchooling': ?firstSchooling,
      'confirmedBy': ?confirmedBy,
    },
    'student': {
      'id': 's1',
      'firstName': 'Amina',
      'lastName': 'Moke',
      'gender': 'FEMALE',
      'dateOfBirth': '2015-04-02',
    },
    'parents': <Object>[],
    'serverUpdatedAt': serverUpdatedAt,
  };

  Future<Map<String, Object?>> enrollment() async =>
      (await db.query('enrollments', where: "id = 'e1'")).single;

  Future<void> upsert(Map<String, dynamic> json, int at) =>
      EnrollmentReconciliationDao(db).upsertEnrollmentSnapshots([
        EnrollmentAggregateSnapshotDto.fromJson(json),
      ], syncedAt: at);

  group('snapshot', () {
    test('firstSchooling et confirmedBy descendent', () async {
      await upsert(
        snapshotJson(
          firstSchooling: true,
          confirmedBy: {'id': 'u1', 'name': 'BOFUNDA Alain'},
        ),
        1,
      );
      final e = await enrollment();
      expect(e['first_schooling'], 1);
      expect(e['confirmed_by_id'], 'u1');
      expect(e['confirmed_by_name'], 'BOFUNDA Alain');
    });

    test('un serveur muet : firstSchooling faux, auteur connu gardé', () async {
      await upsert(
        snapshotJson(
          firstSchooling: true,
          confirmedBy: {'id': 'u1', 'name': 'BOFUNDA Alain'},
        ),
        1,
      );
      await upsert(snapshotJson(serverUpdatedAt: '2026-09-06T08:00:00Z'), 2);
      final e = await enrollment();
      expect(e['first_schooling'], 0);
      expect(e['confirmed_by_name'], 'BOFUNDA Alain');
    });

    test('le delta porte aussi l’auteur, sans effacer s’il se tait', () async {
      await upsert(snapshotJson(), 1);
      final reconciliation = EnrollmentReconciliationDao(db);
      Map<String, dynamic> delta(String at, {Object? by}) => {
        'id': 'e1',
        'studentId': 's1',
        'status': 'COMPLETED',
        'updatedAt': at,
        'serverUpdatedAt': at,
        'confirmedBy': ?by,
      };
      await reconciliation.applyEnrollmentDelta([
        EnrollmentDeltaDto.fromJson(
          delta('2026-09-07T08:00:00Z', by: {'id': 'u2', 'name': 'KASA Léa'}),
        ),
      ], syncedAt: 3);
      expect((await enrollment())['confirmed_by_name'], 'KASA Léa');

      await reconciliation.applyEnrollmentDelta([
        EnrollmentDeltaDto.fromJson(delta('2026-09-08T08:00:00Z')),
      ], syncedAt: 4);
      expect((await enrollment())['confirmed_by_id'], 'u2');
    });
  });

  test('auteur : objet vide ou absent ⇒ null', () {
    expect(AuthorRefDto.tryParse(null), isNull);
    expect(AuthorRefDto.tryParse(const <String, Object?>{}), isNull);
    expect(AuthorRefDto.tryParse({'id': 'u1'})?.id, 'u1');
  });

  test('désactivation : les deux auteurs vont dans la ligne', () {
    final dto = SuspensionPeriodDto.tryParse({
      'id': 'sp1',
      'enrollmentId': 'e1',
      'studentId': 's1',
      'academicYearId': 'ay-1',
      'suspendedAt': '2026-10-01T08:00:00Z',
      'reactivatedAt': '2026-10-05T08:00:00Z',
      'suspendedByUser': {'id': 'u1', 'name': 'BOFUNDA Alain'},
      'reactivatedByUser': {'id': 'u2', 'name': 'KASA Léa'},
    })!;
    final row = dto.toRow(schoolId: 'sch', nowMs: 1);
    expect(row['suspended_by_user_name'], 'BOFUNDA Alain');
    expect(row['reactivated_by_user_id'], 'u2');
  });

  test('photo et pièce : leur auteur se lit', () {
    final photo = StudentPhotoStateDto.tryParse({
      'studentId': 's1',
      'sha256': 'ABC',
      'updatedBy': {'id': 'u1', 'name': 'BOFUNDA Alain'},
    })!;
    expect(photo.authorColumns, {
      'updated_by_id': 'u1',
      'updated_by_name': 'BOFUNDA Alain',
    });
    final document = PulledStudentDocument.tryParse({
      'id': 'd1',
      'studentId': 's1',
      'mimeType': 'image/jpeg',
      'createdBy': {'id': 'u2', 'name': 'KASA Léa'},
    })!;
    expect(document.createdBy?.name, 'KASA Léa');
  });

  group('journal du dossier', () {
    final page = DossierEventPageDto.fromJson({
      'items': [
        {
          'id': 'ev1',
          'enrollmentId': 'e1',
          'studentId': 's1',
          'academicYearId': 'ay-1',
          'kind': 'EDITED',
          'sections': ['IDENTITY', 'GUARDIANS'],
          'missing': <String>[],
          'occurredAt': '2026-10-02T09:00:00Z',
          'author': {'id': 'u1', 'name': 'BOFUNDA Alain'},
          'serverUpdatedAt': '2026-10-02T09:00:01Z',
        },
        {
          'id': 'ev0',
          'enrollmentId': 'e1',
          'kind': 'CONFIRMED',
          'missing': ['PREVIOUS_YEAR'],
          'occurredAt': '2026-09-05T13:40:00Z',
        },
        // Illisible (sans instant) : écartée, le reste passe.
        {'id': 'ev-bad', 'enrollmentId': 'e1', 'kind': 'EDITED'},
      ],
      'hasMore': false,
      'serverTime': '2026-10-02T09:00:02Z',
    });

    test('la page se lit, la ligne illisible est écartée', () {
      expect(page.items.map((e) => e.id), ['ev1', 'ev0']);
      expect(page.skipped, 1);
      expect(page.items.first.sections, ['IDENTITY', 'GUARDIANS']);
      expect(page.items.first.author?.name, 'BOFUNDA Alain');
    });

    test('la copie locale : rejouable, plus récente d’abord', () async {
      final dao = DossierEventDao(db);
      await dao.applyPulled(page.items);
      await dao.applyPulled(page.items);

      final rows = await db.query(DossierEventDao.table);
      expect(rows, hasLength(2));
      expect(jsonDecode(rows.first['sections']! as String), isA<List>());

      final events = await dao.eventsOf('e1');
      expect(events.map((e) => e.id), ['ev1', 'ev0']);
      expect(events.last.missing, ['PREVIOUS_YEAR']);
      expect(events.first.authorName, 'BOFUNDA Alain');
    });
  });
}
