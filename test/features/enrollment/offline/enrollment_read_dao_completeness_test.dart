import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';

import '../../offline_full_db.dart';

/// La liste locale porte les manques (R3) et la classe de l'année.
void main() {
  late Database db;

  setUp(() async => db = await openFullOfflineDb());
  tearDown(() async => db.close());

  Future<void> seed({
    String firstName = 'Daniel',
    String? municipality = 'Lemba',
    String? neighborhood = 'Mont-Amba',
    String? previousSchool = 'C.S. La Grâce',
    List<String?> guardianPhones = const ['+243816939060'],
  }) async {
    await db.insert('students', {
      'id': 'stu-1',
      'first_name': firstName,
      'last_name': 'Kabongo',
      'surname': 'Mwamba',
      'gender': 'MALE',
      'date_of_birth': '2013-09-10',
      'birth_place': 'Kinshasa',
      'nationality': 'Congolaise (R.D. Congo)',
      'municipality': municipality,
      'neighborhood': neighborhood,
      'sync_status': 'SYNCED',
      'updated_at': 1,
    });
    await db.insert('enrollments', {
      'id': 'e1',
      'student_id': 'stu-1',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'COMPLETED',
      'academic_year_id': 'ay-1',
      'enrollment_date': '2026-09-01',
      'previous_school_name': previousSchool,
      'sync_status': 'SYNCED',
      'updated_at': 1,
    });
    for (var i = 0; i < guardianPhones.length; i++) {
      await db.insert('parents', {
        'id': 'p$i',
        'first_name': 'Joseph',
        'last_name': 'Kabongo',
        'phone_number': guardianPhones[i],
        'sync_status': 'SYNCED',
        'updated_at': 1,
      });
      await db.insert('student_parent', {
        'student_id': 'stu-1',
        'parent_id': 'p$i',
      });
    }
  }

  Future<List<DossierGap>> gaps() async =>
      (await EnrollmentReadDao(db).getEnrollments()).single.dossierGaps;

  test('dossier complet : aucun manque', () async {
    await seed();
    expect(await gaps(), isEmpty);
  });

  test('prénom vide, adresse, année précédente et tuteur manquants', () async {
    await seed(
      firstName: '',
      municipality: null,
      neighborhood: null,
      previousSchool: null,
      guardianPhones: const [],
    );
    // Date et lieu de naissance connus dans le jeu d'essai : seuls les
    // quatre autres manques.
    expect(await gaps(), const [
      DossierGap.firstName,
      DossierGap.address,
      DossierGap.previousYear,
      DossierGap.guardian,
    ]);
  });

  test('un tuteur sans numéro ne rend pas le dossier joignable', () async {
    await seed(guardianPhones: const [null]);
    expect(await gaps(), [DossierGap.guardian]);
  });

  test('un second tuteur joignable suffit', () async {
    await seed(guardianPhones: const [null, '+243991234567']);
    expect(await gaps(), isEmpty);
  });

  test('la classe ACTIVE de l\'année vient du rôle des classes', () async {
    await seed();
    await db.insert('ref_classrooms', {
      'id': 'c4',
      'academic_year_id': 'ay-1',
      'name': '4e C',
    });
    await db.insert('ref_classroom_members', {
      'id': 'm1',
      'student_id': 'stu-1',
      'classroom_id': 'c4',
      'academic_year_id': 'ay-1',
      'student_first_name': 'Daniel',
      'student_last_name': 'Kabongo',
      'status': 'ACTIVE',
    });
    final item = (await EnrollmentReadDao(db).getEnrollments()).single;
    expect(item.classroomId, 'c4');
    expect(item.classroomName, '4e C');
  });
}
