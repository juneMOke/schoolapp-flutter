import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/reenrollment_info.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/reenrollment_ids.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/class_reenrollment_plan.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_summary.dart';

EnrollmentSummary _candidate(
  String id, {
  bool adjourned = false,
  String? batch,
  String enrollmentId = '',
  bool lastLevel = false,
}) => EnrollmentSummary(
  enrollmentId: enrollmentId,
  enrollmentCode: '',
  status: 'PENDING',
  student: StudentSummary(
    id: '00000000-0000-4000-8000-00000000000$id',
    firstName: 'P',
    lastName: 'N$id',
    surname: '',
    dateOfBirth: '2014-01-01',
    gender: Gender.male,
  ),
  reenrollment: ReenrollmentInfo(
    adjourned: adjourned,
    previousLevelName: '5ème primaire',
    previousLevelGroupName: 'Primaire',
    batchStatus: batch,
    lastLevel: lastLevel,
  ),
);

void main() {
  final referential = [
    const SchoolLevelGroupBundle(
      group: SchoolLevelGroup(
        id: 'g-prim',
        name: 'Primaire',
        code: 'P',
        displayOrder: 1,
      ),
      levels: [
        SchoolLevel(
          id: 'l5',
          name: '5ème primaire',
          code: 'P5',
          displayOrder: 5,
          splitIntoClassrooms: true,
        ),
        SchoolLevel(
          id: 'l6',
          name: '6ème primaire',
          code: 'P6',
          displayOrder: 6,
          splitIntoClassrooms: true,
        ),
      ],
    ),
  ];

  test('admis, ajournés exclus et nommés, déjà réinscrits comptés', () {
    final plan = ClassReenrollmentPlan.of(
      [
        _candidate('1'),
        _candidate('2'),
        _candidate('3', adjourned: true),
        _candidate('4', enrollmentId: 'enr-local'),
        _candidate('5', batch: 'APPLIED'),
        _candidate('6', batch: 'PENDING'),
        _candidate('7', lastLevel: true),
      ],
      referential: referential,
      targetAcademicYearId: 'ay-n',
      enrollmentDate: '2026-09-05',
    );
    expect(plan.admitted, hasLength(2));
    expect(plan.adjourned.single.student.lastName, 'N3');
    expect(plan.alreadyReenrolled, 2);
    expect(plan.previousLevelName, '5ème primaire');
    expect(plan.targetLevelName, '6ème primaire');
    final line = plan.admitted.first.line;
    expect(line.schoolLevelId, 'l6');
    expect(
      line.enrollmentId,
      ReenrollmentIds.enrollmentId(
        studentId: '00000000-0000-4000-8000-000000000001',
        targetAcademicYearId: 'ay-n',
      ),
    );
  });

  test('une classe entièrement réinscrite : plus d\'admis', () {
    final plan = ClassReenrollmentPlan.of(
      [_candidate('1', batch: 'ALREADY_ENROLLED')],
      referential: referential,
      targetAcademicYearId: 'ay-n',
      enrollmentDate: '2026-09-05',
    );
    expect(plan.admitted, isEmpty);
    expect(plan.alreadyReenrolled, 1);
  });
}
