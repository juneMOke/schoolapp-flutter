import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_etape.dart';

/// Les vecteurs partagés du back (`etape-vectors.json`). L'écran ne calcule pas
/// le total épreuves : il le reçoit (cote, ou `calculee` déjà arrondie à 2
/// décimales). On rejoue donc l'étape à partir du TE attendu et de l'éval.
void main() {
  final json =
      jsonDecode(
            File(
              'test/fixtures/academics/etape-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final cases = (json['cases'] as List).cast<Map<String, dynamic>>();

  int? centis(Object? decimal) =>
      decimal == null ? null : (double.parse(decimal as String) * 100).round();

  test('les vecteurs sont là', () => expect(cases, isNotEmpty));

  for (final c in cases) {
    test(c['name'], () {
      final input = c['input'] as Map<String, dynamic>;
      final expected = c['expected'] as Map<String, dynamic>;
      final result = etapeOf(
        centis(expected['totalEpreuves']),
        centis(input['evalEtape']),
      );
      expect(result?.centis, centis(expected['etape']));
      final statut = switch (result) {
        null => 'NON_NOTEE',
        CoteEtape(partielle: true) => 'PARTIELLE',
        _ => 'COMPLETE',
      };
      expect(statut, expected['statut']);
    });
  }
}
