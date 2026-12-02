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
}
