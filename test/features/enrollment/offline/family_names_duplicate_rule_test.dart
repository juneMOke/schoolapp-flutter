import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_duplicate_level.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/enrollment_identity.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/duplicate/family_names_duplicate_rule.dart';

EnrollmentIdentity _id(String first, String date) => EnrollmentIdentity(
  lastName: 'ILUNGA',
  surname: 'NSIMBA',
  firstName: first,
  dateOfBirth: date,
);

void main() {
  test('Q21 : nom + post-nom + (prénom ou date)', () {
    final rule = FamilyNamesDuplicateRule(_id('Benoît', '2023-06-02'));
    expect(
      rule.match(_id('benoit', '2023-06-02T00:00:00Z')),
      EnrollmentDuplicateLevel.certain,
    );
    expect(
      rule.match(_id('Joseph', '2023-06-02')),
      EnrollmentDuplicateLevel.probable,
    );
    expect(
      rule.match(_id('Benoit', '2020-01-01')),
      EnrollmentDuplicateLevel.possible,
    );
    expect(rule.match(_id('Joseph', '2020-01-01')), isNull);
  });

  test('sans prénom ni date saisis : aucun rapprochement', () {
    expect(
      FamilyNamesDuplicateRule(_id('', '')).match(_id('Joseph', '')),
      isNull,
    );
  });

  test('autre post-nom : jamais', () {
    final rule = FamilyNamesDuplicateRule(_id('Benoît', '2023-06-02'));
    expect(
      rule.match(
        const EnrollmentIdentity(
          lastName: 'ILUNGA',
          surname: 'KANKU',
          firstName: 'Benoît',
          dateOfBirth: '2023-06-02',
        ),
      ),
      isNull,
    );
  });
}
