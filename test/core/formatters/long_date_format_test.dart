import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/l10n/app_localizations_en.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

void main() {
  final fr = AppLocalizationsFr();

  test('« 29 novembre 2026 »', () {
    expect(formatLongDay(DateTime(2026, 11, 29), fr), '29 novembre 2026');
  });

  test('« 1er » pour le premier du mois', () {
    expect(formatLongDay(DateTime(2026, 12, 1), fr), '1er décembre 2026');
  });

  test('anglais : « November 29, 2026 »', () {
    expect(
      formatLongDay(DateTime(2026, 11, 29), AppLocalizationsEn()),
      'November 29, 2026',
    );
  });
}
