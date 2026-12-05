import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations_en.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

void main() {
  test('le pourcentage suit la langue et le signe typographique', () {
    final fr = AppLocalizationsFr();
    final en = AppLocalizationsEn();
    expect(FeesLabels.percent(34, fr), '+34 %');
    expect(FeesLabels.percent(-12, fr), '−12 %');
    expect(FeesLabels.percent(0, fr), '0 %');
    expect(FeesLabels.percent(34, en), '+34%');
  });

  test('le dollar d’abord, puis le franc, puis le reste par code', () {
    expect(FeesLabels.inCurrencyOrder(['EUR', 'CDF', 'USD'], (c) => c), [
      'USD',
      'CDF',
      'EUR',
    ]);
  });

  group('axe de la courbe', () {
    test('trois graduations rondes au-dessus du plus haut point', () {
      // 4 281 $ → pas de 2 000 $ → 6 000 $.
      expect(FeesLabels.axisMax(428100), 600000);
      // 8 732 500 FC → pas de 5 M → 15 M.
      expect(FeesLabels.axisMax(873250000), 1500000000);
      expect(FeesLabels.axisMax(0), greaterThan(0));
    });

    test('libellés courts, en k et en M', () {
      expect(FeesLabels.axisMoney(400000, 'USD'), '4\u00a0000\u00a0\$');
      expect(FeesLabels.axisMoney(75000000, 'CDF'), '750 k\u00a0FC');
      expect(FeesLabels.axisMoney(750000000, 'CDF'), '7,5 M\u00a0FC');
      expect(FeesLabels.axisMoney(0, 'CDF'), '0\u00a0FC');
    });
  });
}
