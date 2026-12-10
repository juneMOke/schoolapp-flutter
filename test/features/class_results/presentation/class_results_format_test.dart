import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations_en.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

/// La fiche d'un élève montre une décimale : 49,6 ne se lit pas « 50 ».
void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  test('une décimale, virgule en français, point en anglais', () {
    expect(ClassResultsFormat.tenth(fr, 49.6, seuil: 50), '49,6');
    expect(ClassResultsFormat.tenth(en, 49.6, seuil: 50), '49.6');
    expect(ClassResultsFormat.tenth(fr, 62, seuil: 50), '62,0');
  });

  test('sous le seuil, arrondi vers le bas : jamais « 50,0 » en rouge', () {
    expect(ClassResultsFormat.tenth(fr, 49.96, seuil: 50), '49,9');
    expect(ClassResultsFormat.tenth(fr, 49.9, seuil: 50), '49,9');
    expect(ClassResultsFormat.tenth(fr, 49.66, seuil: 50), '49,6');
    expect(
      ClassResultsFormat.percentTenth(fr, 49.6, seuil: 50),
      contains('49,6'),
    );
  });

  test('au-dessus du seuil, arrondi au plus proche', () {
    expect(ClassResultsFormat.tenth(fr, 50, seuil: 50), '50,0');
    expect(ClassResultsFormat.tenth(fr, 62.66, seuil: 50), '62,7');
  });

  test('sans valeur : un tiret', () {
    expect(ClassResultsFormat.tenth(fr, null, seuil: 50), '—');
    expect(ClassResultsFormat.percentTenth(fr, null, seuil: 50), '—');
  });
}
