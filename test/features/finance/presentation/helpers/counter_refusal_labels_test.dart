import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_error_codes.dart';
import 'package:school_app_flutter/features/finance/presentation/helpers/counter_refusal_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations_en.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

void main() {
  test(
    'chaque refus du guichet v2 a son message, en français et en anglais',
    () {
      for (final l10n in [AppLocalizationsFr(), AppLocalizationsEn()]) {
        final labels = {
          for (final refusal in CounterRefusal.values)
            counterRefusalLabel(l10n, refusal),
        };
        expect(labels, hasLength(CounterRefusal.values.length));
      }
    },
  );

  test('les cinq codes du serveur sont terminaux et reconnus', () {
    for (final code in [
      FinanceErrorCodes.tenderSumMismatch,
      FinanceErrorCodes.tenderRoundingOutOfRange,
      FinanceErrorCodes.changeGivenNotAllowed,
      FinanceErrorCodes.mobileMoneyConversionNotAllowed,
      FinanceErrorCodes.mobileMoneyReferenceRequired,
    ]) {
      expect(FinanceErrorCodes.isClientDefect(code), isTrue, reason: code);
      expect(FinanceErrorCodes.isTransient(code), isFalse, reason: code);
      expect(CounterRefusal.fromCode(code), isNotNull, reason: code);
    }
  });

  test('le code se lit en tête de la raison d’un échec d’outbox', () {
    final l10n = AppLocalizationsFr();
    expect(
      FinanceErrorCodes.codeOf(
        'CHANGE_GIVEN_NOT_ALLOWED — un rendu de 50 en USD…',
      ),
      'CHANGE_GIVEN_NOT_ALLOWED',
    );
    expect(
      FinanceErrorCodes.codeOf('MOBILE_MONEY_REFERENCE_REQUIRED'),
      'MOBILE_MONEY_REFERENCE_REQUIRED',
    );
    expect(FinanceErrorCodes.codeOf('HTTP 500 — boom'), isNull);
    expect(
      counterRefusalLabelOfReason(l10n, 'MOBILE_MONEY_REFERENCE_REQUIRED'),
      l10n.counterRefusalMobileMoneyReference,
    );
    expect(counterRefusalLabelOfReason(l10n, 'AMBIGUOUS_FEE_CODE'), isNull);
  });
}
