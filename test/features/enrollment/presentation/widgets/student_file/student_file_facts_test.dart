import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/gender.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/context/enrollment_detail_policy.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/student_file/student_file_facts.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/features/student/domain/entities/student_detail.dart';

StudentDetail _student({String first = 'JOSUÉ', String surname = 'KASONGO'}) =>
    StudentDetail(
      id: 's1',
      firstName: first,
      lastName: 'ILUNGA',
      surname: surname,
      dateOfBirth: '2013-09-10',
      gender: Gender.male,
      birthPlace: '',
      nationality: '',
      city: '',
      district: '',
      municipality: '',
      neighborhood: '',
      address: '',
      schoolLevel: const SchoolLevel(
        id: '',
        name: '',
        code: '',
        displayOrder: 0,
        splitIntoClassrooms: false,
      ),
      schoolLevelGroup: const SchoolLevelGroup(id: '', name: '', code: ''),
    );

ParentSummary _parent(String id, {String? phone, bool primary = false}) =>
    ParentSummary(
      id: id,
      firstName: 'P',
      lastName: id,
      identificationNumber: '',
      phoneNumber: phone,
      email: '',
      relationshipType: RelationshipType.guardian,
      primaryGuardian: primary,
    );

void main() {
  test('nom complet : Nom · Post-nom · Prénom (R33)', () {
    expect(StudentFileFacts.fullName(_student()), 'ILUNGA KASONGO JOSUÉ');
  });

  test('initiales Nom + Prénom, « IJ » ; sans prénom, le post-nom (V15)', () {
    expect(StudentFileFacts.initials(_student()), 'IJ');
    expect(StudentFileFacts.initials(_student(first: '')), 'IK');
  });

  test('âge révolu, la veille et le jour de l\'anniversaire (DV2)', () {
    expect(StudentFileFacts.ageOn('2013-09-10', DateTime(2026, 9, 9)), 12);
    expect(StudentFileFacts.ageOn('2013-09-10', DateTime(2026, 9, 10)), 13);
    expect(StudentFileFacts.ageOn('', DateTime(2026)), isNull);
  });

  test('tuteur principal : le principal joignable, sinon le premier (DV3)', () {
    final mute = _parent('a', primary: true);
    final first = _parent('b', phone: '+243 1');
    final main = _parent('c', phone: '+243 2', primary: true);
    expect(StudentFileFacts.primaryGuardian([mute, first, main]), main);
    expect(StudentFileFacts.primaryGuardian([mute, first]), first);
    expect(StudentFileFacts.primaryGuardian([mute]), isNull);
  });

  test('statut : désactivé prime sur les manques (V5)', () {
    expect(
      StudentFileFacts.status(gaps: const [], suspended: false),
      StudentFileStatus.confirmed,
    );
    expect(
      StudentFileFacts.status(
        gaps: const [DossierGap.guardian],
        suspended: false,
      ),
      StudentFileStatus.toComplete,
    );
    expect(
      StudentFileFacts.status(
        gaps: const [DossierGap.guardian],
        suspended: true,
      ),
      StudentFileStatus.suspended,
    );
  });

  test('chaque manque mène à son étape (V9)', () {
    expect(
      StudentFileFacts.stepForGap(DossierGap.firstName),
      EnrollmentWizardStep.personalInfo,
    );
    expect(
      StudentFileFacts.stepForGap(DossierGap.address),
      EnrollmentWizardStep.address,
    );
    expect(
      StudentFileFacts.stepForGap(DossierGap.previousYear),
      EnrollmentWizardStep.previousAcademic,
    );
    expect(
      StudentFileFacts.stepForGap(DossierGap.guardian),
      EnrollmentWizardStep.guardian,
    );
  });
}
