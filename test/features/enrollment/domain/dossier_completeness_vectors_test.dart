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

  test('les vecteurs sont en version 7', () {
    expect(doc['version'], 7);
  });

  for (final vector in (doc['vectors'] as List).cast<Map<String, dynamic>>()) {
    test(vector['name'], () {
      final input = vector['input'] as Map<String, dynamic>;
      final address = input['address'] as Map<String, dynamic>? ?? const {};
      // Année absente (`null`) : une année vide, qui porte le drapeau (v4).
      final previous =
          input['previousYear'] as Map<String, dynamic>? ?? const {};
      final guardians = (input['guardians'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map((g) => (g['phones'] as List).cast<String>())
          .toList();

      final missing = DossierCompleteness.missing(
        DossierCompletenessInput(
          firstName: input['firstName'] as String?,
          // v5 : clé absente = date connue ; `null` explicite = manque.
          dateOfBirth: input.containsKey('dateOfBirth')
              ? input['dateOfBirth'] as String?
              : '2015-01-01',
          // v6 : même règle pour le lieu.
          birthPlace: input.containsKey('birthPlace')
              ? input['birthPlace'] as String?
              : 'Kinshasa',
          // v7 : clé absente = nationalité connue (défaut de la tablette).
          nationality: input.containsKey('nationality')
              ? input['nationality'] as String?
              : 'Congolaise (R.D. Congo)',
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

  // Hors du fichier partagé (aucun vecteur ne le couvre) : sans année du
  // tout, une première scolarisation n'a pas de manque non plus.
  test('première scolarisation sans année du tout : aucun manque', () {
    final missing = DossierCompleteness.missing(
      const DossierCompletenessInput(
        nationality: 'Congolaise (R.D. Congo)',
        firstName: 'Benoît',
        dateOfBirth: '2016-05-02',
        birthPlace: 'Kinshasa',
        municipality: 'Gombe',
        neighborhood: 'Batetela',
        previousYearValues: [],
        guardianPhones: [
          ['+243823594368'],
        ],
        firstSchooling: true,
      ),
    );
    expect(missing, isEmpty);
  });

  test('fromWire relit chaque code et ignore l\'inconnu', () {
    for (final gap in DossierGap.values) {
      expect(DossierGap.fromWire(gap.wire), gap);
    }
    expect(DossierGap.fromWire('NOPE'), isNull);
  });
}
