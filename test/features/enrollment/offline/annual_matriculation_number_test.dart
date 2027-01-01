import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_ack_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_duplicate_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_seed_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/rules/annual_matriculation_number.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

void main() {
  group('compose (miroir du serveur)', () {
    test('préfixe et séquence du classique, niveau au milieu', () {
      expect(
        AnnualMatriculationNumber.compose('CF-2026-000018', 'P4'),
        'CF-P4-000018',
      );
      expect(
        AnnualMatriculationNumber.compose(' A-B-2026-000018 ', 'HG-SCI-1'),
        'A-B-HG-SCI-1-000018',
      );
    });

    test('hors catalogue ou format importé : rien', () {
      expect(AnnualMatriculationNumber.compose('CF-2026-000018', null), isNull);
      expect(AnnualMatriculationNumber.compose('CF-2026-000018', ' '), isNull);
      expect(AnnualMatriculationNumber.compose('ANCIEN 42', 'P4'), isNull);
      expect(AnnualMatriculationNumber.compose(null, 'P4'), isNull);
    });
  });

  group('sur la tablette', () {
    late Database db;

    setUp(() async {
      db = await openFullOfflineDb();
      for (final (id, code) in [('p4', 'P4'), ('libre', null)]) {
        await db.insert('ref_school_levels', {
          'id': id,
          'name': id,
          'code': id,
          'level_group_id': 'g',
          'catalog_level_code': code,
        });
      }
    });
    tearDown(() => db.close());

    Future<void> seed({
      String level = 'p4',
      String status = 'PENDING_SYNC',
      String? classic,
    }) async {
      await db.insert('students', {
        'id': 's1',
        'first_name': 'Amina',
        'last_name': 'MOKE',
        'gender': 'FEMALE',
        'date_of_birth': '2015-04-02',
        'matriculation_number': classic,
        'sync_status': status,
        'updated_at': 1,
      });
      await db.insert('enrollments', {
        'id': 'e1',
        'student_id': 's1',
        'enrollment_type': 'NEW_ENROLLMENT',
        'status': 'IN_PROGRESS',
        'academic_year_id': 'y26',
        'school_level_id': level,
        'enrollment_date': '2026-09-01',
        'sync_status': status,
        'updated_at': 1,
      });
    }

    Future<void> ack() => EnrollmentAckDao(db).applyEnrollmentAck(
      const EnrollmentAggregateResponse(
        enrollment: ResponseEnrollment(id: 'e1', status: 'COMPLETED'),
        student: ResponseStudent(
          id: 's1',
          matriculationNumber: 'GO-2026-000014',
        ),
      ),
      enrollmentId: 'e1',
      nowMs: 2,
    );

    test('dès l’accusé, le dossier et la liste lisent l’annuel ; la clé '
        'classique ne bouge pas', () async {
      await seed();
      await ack();
      final detail = (await EnrollmentReadDao(db).getDetail('e1'))!;
      expect(detail.displayMatricule, 'GO-P4-000014');
      expect(detail.student.matriculationNumber, 'GO-2026-000014');
      final known = await EnrollmentDuplicateDao(db).currentYearIdentities(
        academicYearId: 'y26',
        excludedStudentId: 'x',
        excludedEnrollmentId: 'x',
      );
      expect(known.single.details?.matriculationNumber, 'GO-P4-000014');
    });

    test('niveau hors catalogue : le classique reste montré', () async {
      await seed(level: 'libre');
      await ack();
      final detail = (await EnrollmentReadDao(db).getDetail('e1'))!;
      expect(detail.displayMatricule, 'GO-2026-000014');
    });

    test('un élève déjà connu a son annuel dès la confirmation', () async {
      await seed(status: 'DRAFT', classic: 'GO-2025-000676');
      expect(
        await EnrollmentDraftDao(db).finalizeDraft('e1', nowMs: 3),
        isTrue,
      );
      final detail = (await EnrollmentReadDao(db).getDetail('e1'))!;
      expect(detail.displayMatricule, 'GO-P4-000676');
    });

    test(
      'la cohorte de l’an dernier montre l’annuel de l’an dernier',
      () async {
        await db.insert('ref_previous_year_students', {
          'student_id': 's9',
          'matriculation_number': 'GO-2025-000676',
          'first_name': 'Patrick',
          'last_name': 'ILUNGA',
          'gender': 'MALE',
          'date_of_birth': '2015-01-01',
          'previous_school_level_id': 'p4',
        });
        final c = (await EnrollmentSeedDao(
          db,
        ).findReenrollmentCandidateByStudentId('s9'))!;
        expect(c.displayMatricule, 'GO-P4-000676');
        expect(c.matriculationNumber, 'GO-2025-000676');
      },
    );
  });
}
