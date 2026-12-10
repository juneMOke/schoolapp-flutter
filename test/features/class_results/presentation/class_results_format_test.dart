import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations_en.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

/// La fiche d'un élève montre une décimale : 49,6 ne se lit pas « 50 ».
void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  test('une décimale, virgule en français, point en anglais', () {
    expect(ClassResultsFormat.tenth(fr, 49.6), '49,6');
    expect(ClassResultsFormat.tenth(en, 49.6), '49.6');
    expect(ClassResultsFormat.tenth(fr, 62), '62,0');
  });

  test('sous le seuil, le chiffre ne monte pas au seuil', () {
    expect(ClassResultsFormat.tenth(fr, 49.94), '49,9');
    expect(ClassResultsFormat.percentTenth(fr, 49.6), contains('49,6'));
  });

  test('sans valeur : un tiret', () {
    expect(ClassResultsFormat.tenth(fr, null), '—');
    expect(ClassResultsFormat.percentTenth(fr, null), '—');
  });
}
