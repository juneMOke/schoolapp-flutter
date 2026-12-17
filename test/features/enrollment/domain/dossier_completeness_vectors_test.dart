import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Vecteurs partagés avec le serveur (R3) : même fichier des deux côtés.
void main() {
  final doc =
      jsonDecode(
            File(
              'test/fixtures/inscriptions/dossier-completeness-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;

  test('les vecteurs sont en version 4', () {
    expect(doc['version'], 4);
  });

  for (final vector in (doc['vectors'] as List).cast<Map<String, dynamic>>()) {
    test(vector['name'], () {
      final input = vector['input'] as Map<String, dynamic>;
      final address = input['address'] as Map<String, dynamic>;
      final previous = input['previousYear'] as Map<String, dynamic>;
      final guardians = (input['guardians'] as List)
          .cast<Map<String, dynamic>>()
          .map((g) => (g['phones'] as List).cast<String>())
          .toList();

      final missing = DossierCompleteness.missing(
        DossierCompletenessInput(
          firstName: input['firstName'] as String?,
          municipality: address['municipality'] as String?,
          neighborhood: address['neighborhood'] as String?,
          previousYearValues: previous.values.toList(),
          guardianPhones: guardians,
          // v4 : clé facultative, absente = faux.
          firstSchooling: (input['firstSchooling'] as bool?) ?? false,
        ),
      );

      expect(
        missing.map((gap) => gap.wire).toList(),
        (vector['missing'] as List).cast<String>(),
      );
    });
  }

  test('fromWire relit chaque code et ignore l\'inconnu', () {
    for (final gap in DossierGap.values) {
      expect(DossierGap.fromWire(gap.wire), gap);
    }
    expect(DossierGap.fromWire('NOPE'), isNull);
  });
}
