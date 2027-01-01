import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fee_editor_messages.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les refus du serveur (contrat §1.2, avenant B1) ont chacun leur phrase.
void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));

  String? of(Failure f) => FeeEditorMessages.failure(
    f,
    l10n,
    yearName: '2026-2027',
    currency: 'USD',
  );

  ApiValidationFailure refused(String code, [Map<String, dynamic>? details]) =>
      ApiValidationFailure(
        code: ApiErrorCode.unprocessable,
        detailCode: code,
        details: details,
      );

  test('les codes de l’avenant B1 sont traduits', () {
    expect(of(refused('FEE_CODE_LOCKED')), l10n.finFeesErrCodeLocked);
    expect(of(refused('FEE_CURRENCY_LOCKED')), l10n.finFeesErrCurrencyLocked);
    expect(of(refused('INSTALLMENT_RANKS_INVALID')), l10n.finFeesErrRanks);
    expect(of(refused('ACADEMIC_YEAR_REQUIRED')), l10n.finFeesErrYearRequired);
    expect(of(refused('UNKNOWN_SCHOOL_LEVEL')), l10n.finFeesErrUnknownLevel);
    expect(of(refused('DUPLICATE_LEVEL')), l10n.finFeesErrDuplicateLevel);
  });

  test('la somme refusée reprend les chiffres du serveur', () {
    final message = of(
      refused('INSTALLMENTS_SUM_MISMATCH', {'sum': 9000, 'total': 10000}),
    );
    expect(message, isNot(l10n.finFeesErrServer));
    expect(message, contains('90'));
    expect(message, contains('100'));
  });

  test('404 FEE_ITEM_NOT_FOUND et code inconnu', () {
    expect(of(const NotFoundFailure()), l10n.finFeesErrNotFound);
    expect(of(refused('SOMETHING_NEW')), l10n.finFeesErrServer);
  });
}
