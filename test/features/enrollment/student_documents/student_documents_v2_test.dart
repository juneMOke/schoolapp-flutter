import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/report_card_levels_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_pull_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/student_documents_cubit.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

Map<String, Object?> _wire(
  String id, {
  String kind = 'REPORT_CARD',
  String year = 'ay-old',
  String? levelId = 'lvl-old-p3',
  String? levelKey = 'P3',
  String? removedAt,
}) => {
  'id': id,
  'studentId': 'stu-1',
  'academicYearId': year,
  'kind': kind,
  'mimeType': 'application/pdf',
  'sizeBytes': 1200,
  'originalName': '$id.pdf',
  'createdAt': '2025-10-01T08:00:00Z',
  'schoolLevelId': levelId,
  'levelKey': levelKey,
  'levelName': levelKey == null ? null : '3ème',
  'removedAt': removedAt,
};

void main() {
  late Database db;

  setUp(() async => db = await openFullOfflineDb());
  tearDown(() async => db.close());

  group('flux student.documents', () {
    test('une pièce du serveur descend « envoyée », avec sa classe', () async {
      final pulled = [PulledStudentDocument.tryParse(_wire('d1'))!];
      final r = await StudentDocumentPullDao(
        db,
      ).applyPulled(pulled, schoolId: 's-1', nowMs: 1);
      expect(r.upserted, 1);
      final docs = await StudentDocumentDao(db).live('stu-1');
      expect(docs.single.state, StudentDocumentState.synced);
      expect(docs.single.academicYearId, 'ay-old');
      expect(docs.single.level?.levelKey, 'P3');
    });

    test('une pierre tombale efface la copie locale', () async {
      final dao = StudentDocumentPullDao(db);
      await dao.applyPulled(
        [PulledStudentDocument.tryParse(_wire('d1'))!],
        schoolId: 's-1',
        nowMs: 1,
      );
      final r = await dao.applyPulled(
        [
          PulledStudentDocument.tryParse(
            _wire('d1', removedAt: '2026-01-01T00:00:00Z'),
          )!,
        ],
        schoolId: 's-1',
        nowMs: 2,
      );
      expect(r.erased, ['d1']);
      expect(await StudentDocumentDao(db).live('stu-1'), isEmpty);
    });

    test(
      'une pièce encore en attente sur l\'appareil n\'est pas écrasée',
      () async {
        await StudentDocumentDao(db).add(
          const StudentDocumentUpload(
            id: 'd1',
            studentId: 'stu-1',
            academicYearId: 'ay-1',
            kind: StudentDocumentKind.other,
            fileName: 'local.pdf',
            mimeType: 'application/pdf',
            sizeBytes: 10,
            sha256: null,
            capturedAt: '2026-09-29T07:00:00Z',
          ),
          schoolId: 's-1',
          nowMs: 1,
        );
        await StudentDocumentPullDao(db).applyPulled(
          [PulledStudentDocument.tryParse(_wire('d1'))!],
          schoolId: 's-1',
          nowMs: 2,
        );
        final doc = (await StudentDocumentDao(db).live('stu-1')).single;
        expect(doc.state, StudentDocumentState.pending);
        expect(doc.fileName, 'local.pdf');
      },
    );
  });

  test('le bulletin part avec sa classe dans la file', () async {
    await StudentDocumentDao(db).add(
      const StudentDocumentUpload(
        id: 'd2',
        studentId: 'stu-1',
        academicYearId: 'ay-1',
        kind: StudentDocumentKind.reportCard,
        level: ReportCardLevel(
          schoolLevelId: 'lvl-p3',
          levelKey: 'P3',
          levelName: '3ème',
        ),
        fileName: 'b.pdf',
        mimeType: 'application/pdf',
        sizeBytes: 10,
        sha256: null,
        capturedAt: '2026-09-29T07:00:00Z',
      ),
      schoolId: 's-1',
      nowMs: 1,
    );
    final payload =
        jsonDecode(
              (await db.query(
                    'outbox',
                    where: "id = 'STUDENT_DOCUMENT:d2'",
                  )).single['payload']!
                  as String,
            )
            as Map<String, dynamic>;
    expect(payload['schoolLevelId'], 'lvl-p3');
    expect(StudentDocumentUpload.tryParse(payload)!.level?.levelKey, 'P3');
  });

  test('classes à demander : celles du cycle, sous le niveau visé', () async {
    Future<void> level(String id, int order, String code, {String? cat}) =>
        db.insert('ref_school_levels', {
          'id': id,
          'name': 'N$order',
          'code': code,
          'display_order': order,
          'level_group_id': id.startsWith('s') ? 'sec' : 'prim',
          'catalog_level_code': cat,
        });
    await level('p1', 1, 'P1', cat: 'CAT-P1');
    await level('p2', 2, 'P2');
    await level('p3', 3, 'P3');
    await level('p4', 4, 'P4');
    await level('s1', 1, 'S1');
    final levels = await ReportCardLevelsDao(db).below('p4');
    expect(levels.map((l) => l.levelKey), ['CAT-P1', 'P2', 'P3']);
    expect(await ReportCardLevelsDao(db).below('p1'), isEmpty);
    expect(await ReportCardLevelsDao(db).below(null), isEmpty);
  });

  test('un bulletin d\'une autre année se range par levelKey', () {
    final state = StudentDocumentsState(
      reportCardLevels: const [
        ReportCardLevel(
          schoolLevelId: 'new-p3',
          levelKey: 'P3',
          levelName: '3ème',
        ),
      ],
      documents: [
        PulledStudentDocument.tryParse(_wire('d1'))!.document,
        PulledStudentDocument.tryParse(
          _wire('d2', levelId: null, levelKey: null),
        )!.document,
      ],
    );
    expect(state.reportCardsOf(state.reportCardLevels.single).single.id, 'd1');
    expect(state.otherReportCards.single.id, 'd2');
  });
}
