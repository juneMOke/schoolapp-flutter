import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';

void main() {
  test('Nom · Post-nom · Prénom', () {
    expect(
      PersonNameFormat.full(
        lastName: 'Kabongo',
        surname: 'Mwamba',
        firstName: 'Daniel',
      ),
      'Kabongo Mwamba Daniel',
    );
  });

  test('les parties vides ou absentes sautent sans double espace', () {
    expect(
      PersonNameFormat.full(lastName: 'Kabongo', surname: ' ', firstName: null),
      'Kabongo',
    );
    expect(
      PersonNameFormat.full(lastName: 'Ilunga', firstName: 'Josué'),
      'Ilunga Josué',
    );
  });
}
