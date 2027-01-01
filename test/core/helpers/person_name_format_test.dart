import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/helpers/person_name_format.dart';

/// La règle commune d'identité (avenant 6), sur les vecteurs partagés avec
/// le serveur : un cas qui change ici change aussi ses pièces.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/identity/person-name-vectors.json',
            ).readAsStringSync(),
          )
          as List<dynamic>;

  for (final v in vectors.cast<Map<String, dynamic>>()) {
    test(v['case'] as String, () {
      expect(
        PersonNameFormat.full(
          lastName: v['lastName'] as String?,
          surname: v['surname'] as String?,
          firstName: v['firstName'] as String?,
        ),
        v['expected'],
      );
    });
  }

  test('la partie en gras et le prénom se lisent à part', () {
    expect(
      PersonNameFormat.family(lastName: 'Ntumba', surname: 'n/a'),
      'NTUMBA',
    );
    expect(PersonNameFormat.given('N/A'), '');
  });
}
