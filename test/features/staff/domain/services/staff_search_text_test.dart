import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_search_text.dart';

void main() {
  bool finds(String field, String typed) =>
      SearchNormalizationHelper.containsAllWords([
        StaffSearchText.fold(field),
      ], StaffSearchText.fold(typed));

  test('l\'apostrophe courbe vaut la droite, dans les deux sens', () {
    expect(finds('Agent d\u2019entretien', 'd\'entretien'), isTrue);
    expect(finds('Agent d\'entretien', 'd\u2019entretien'), isTrue);
  });

  test('un accent décomposé se plie comme le caractère entier', () {
    expect(finds('Aime\u0301e', 'aimee'), isTrue);
    expect(finds('Aimée', 'aime\u0301e'), isTrue);
  });

  test('les lettres accentuées hors Latin-1 rejoignent leur lettre nue', () {
    expect(finds('MŬKENDI', 'mukendi'), isTrue);
  });

  test('un espace insécable sépare les mots', () {
    expect(finds('KALALA Mutombo Didier', 'didier\u00a0kalala'), isTrue);
  });

  test('un autre mot ne se trouve pas', () {
    expect(finds('Agent d\u2019entretien', 'sentinelle'), isFalse);
  });
}
