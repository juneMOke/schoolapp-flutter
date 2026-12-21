import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/data/first_enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form_mapper.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';

/// Q9 (vecteurs v4) : chaque lecteur local de la règle passe le drapeau — la
/// liste v1, la liste « Première inscription » et l'assistant relu
/// s'accordent avec la règle partagée.
void main() {
  late Database db;

  setUp(() async {
    db = await openFullOfflineDb();
    await db.insert('students', {
      'id': 's1',
      'first_name': 'BENOÎT',
      'last_name': 'ILUNGA',
      'gender': 'MALE',
      'date_of_birth': '2020-03-01',
      'birth_place': 'Kinshasa',
      'nationality': 'Congolaise (R.D. Congo)',
      'municipality': 'Gombe',
      'neighborhood': 'Batetela',
    });
    await db.insert('parents', {
      'id': 'p1',
      'first_name': 'MARIE',
      'last_name': 'ILUNGA',
      'phone_number': '+243823594368',
    });
    await db.insert('student_parent', {'student_id': 's1', 'parent_id': 'p1'});
  });
  tearDown(() async => db.close());

  Future<void> enrollment({required bool firstSchooling}) =>
      db.insert('enrollments', {
        'id': 'e1',
        'student_id': 's1',
        'enrollment_type': 'NEW_ENROLLMENT',
        'status': 'COMPLETED',
        'academic_year_id': 'ay',
        'enrollment_date': '2026-09-05',
        'sync_status': 'SYNCED',
        'first_schooling': firstSchooling ? 1 : 0,
      });

  test('première scolarisation : aucun manque, dans les deux listes', () async {
    await enrollment(firstSchooling: true);
    final v1 = await EnrollmentReadDao(db).getEnrollments(academicYearId: 'ay');
    expect(v1.single.dossierGaps, isEmpty);
    final v2 = await FirstEnrollmentReadDao(db).rowsOf('ay');
    expect(v2.single.gaps, isEmpty);
  });

  test(
    'drapeau faux, année vide : PREVIOUS_YEAR dans les deux listes',
    () async {
      await enrollment(firstSchooling: false);
      final v1 = await EnrollmentReadDao(
        db,
      ).getEnrollments(academicYearId: 'ay');
      expect(v1.single.dossierGaps, [DossierGap.previousYear]);
      final v2 = await FirstEnrollmentReadDao(db).rowsOf('ay');
      expect(v2.single.gaps, [DossierGap.previousYear]);
    },
  );

  test('l\'assistant relit « Première école »', () async {
    await enrollment(firstSchooling: true);
    final detail = (await EnrollmentReadDao(db).getDetail('e1'))!;
    final form = AssistantFormMapper.formOf(detail, fallbackYearId: 'ay');
    expect(form.previousYear.schooling, PreviousSchooling.firstSchool);
  });
}
