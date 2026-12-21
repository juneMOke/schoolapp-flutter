import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_validation.dart';

/// Avenant du 18/12 : une date de naissance inconnue laisse passer
/// l'inscription, monte en `null` (jamais `''` ni une fausse date) et fait du
/// dossier un « à compléter » (BIRTH_DATE).
void main() {
  EnrollmentCommand commandBornOn(
    String dateOfBirth, {
    String birthPlace = 'Kinshasa',
  }) => EnrollmentCommand(
    enrollment: const EnrollmentPayload(
      id: 'e1',
      enrollmentType: 'NEW_ENROLLMENT',
      status: 'IN_PROGRESS',
      academicYearId: 'ay-1',
      schoolLevelId: 'lvl-1',
      schoolLevelGroupId: 'grp-1',
      enrollmentDate: '2026-12-18',
    ),
    student: StudentPayload(
      id: 's1',
      firstName: 'Amina',
      lastName: 'Moke',
      surname: 'Junior',
      gender: 'FEMALE',
      dateOfBirth: dateOfBirth,
      birthPlace: birthPlace,
      nationality: 'CD',
    ),
    parents: const [],
  );

  group('montée vers le serveur', () {
    test('une date inconnue part en null, sur l’inscription et l’élève', () {
      final json = EnrollmentAggregateRequest(commandBornOn('')).toJson();
      final enrollment = json['enrollment'] as Map<String, dynamic>;
      final student = json['student'] as Map<String, dynamic>;
      expect(enrollment.containsKey('dateOfBirth'), isTrue);
      expect(enrollment['dateOfBirth'], isNull);
      expect(student['dateOfBirth'], isNull);
    });

    test('une date connue part telle quelle', () {
      final json = EnrollmentAggregateRequest(
        commandBornOn('2015-04-02'),
      ).toJson();
      expect(
        (json['student'] as Map<String, dynamic>)['dateOfBirth'],
        '2015-04-02',
      );
    });

    test('un lieu inconnu part en null', () {
      final json = EnrollmentAggregateRequest(
        commandBornOn('2015-04-02', birthPlace: ''),
      ).toJson();
      expect((json['student'] as Map<String, dynamic>)['birthPlace'], isNull);
    });

    test('la commande figée garde une date inconnue au rejeu', () {
      final command = commandBornOn('');
      expect(command.student.toJson()['dateOfBirth'], isNull);
      final restored = EnrollmentCommand.fromJson(command.toJson());
      expect(restored.student.dateOfBirth, '');
    });
  });

  group('assistant — étape Identité', () {
    const named = AssistantIdentity(
      lastName: 'MOKE',
      surname: 'JUNIOR',
      birthPlace: 'Kinshasa',
      nationality: 'CD',
      gender: 'FEMALE',
    );

    List<AssistantIssue> issuesOf(AssistantIdentity id) =>
        AssistantValidation.issuesOf(
          AssistantStep.identity,
          AssistantForm(identity: id),
        );

    test('sans date ni case cochée, la date manque', () {
      expect(issuesOf(named), contains(AssistantIssue.dateOfBirth));
    });

    test('« date inconnue » cochée, l’étape passe', () {
      expect(
        issuesOf(named.copyWith(birthDateUnknown: true)),
        isNot(contains(AssistantIssue.dateOfBirth)),
      );
    });

    test('« lieu inconnu » coché, le lieu ne manque plus', () {
      final noPlace = named.copyWith(birthPlace: '', birthDateUnknown: true);
      expect(issuesOf(noPlace), contains(AssistantIssue.birthPlace));
      expect(issuesOf(noPlace.copyWith(birthPlaceUnknown: true)), isEmpty);
    });
  });

  test('un lieu vide rangé sur la tablette est un manque BIRTH_PLACE', () {
    final gaps = DossierCompleteness.missing(
      const DossierCompletenessInput(
        nationality: 'Congolaise (R.D. Congo)',
        firstName: 'Amina',
        dateOfBirth: '2015-04-02',
        birthPlace: '',
        municipality: 'Lemba',
        neighborhood: 'Mont-Amba',
        previousYearValues: ['C.S. La Grâce'],
        guardianPhones: [
          ['+243816939060'],
        ],
      ),
    );
    expect(gaps, [DossierGap.birthPlace]);
  });

  test('une date vide rangée sur la tablette est un manque BIRTH_DATE', () {
    final gaps = DossierCompleteness.missing(
      const DossierCompletenessInput(
        nationality: 'Congolaise (R.D. Congo)',
        firstName: 'Amina',
        dateOfBirth: '',
        birthPlace: 'Kinshasa',
        municipality: 'Lemba',
        neighborhood: 'Mont-Amba',
        previousYearValues: ['C.S. La Grâce'],
        guardianPhones: [
          ['+243816939060'],
        ],
      ),
    );
    expect(gaps, [DossierGap.birthDate]);
  });
}
