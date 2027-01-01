import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_sync_models.dart';

/// Le taux exact et l'arrondi d'une ligne de perçu (guichet v2, avenants A1,
/// A2) : écrits, relus, poussés et descendus sans rien perdre.
void main() {
  test('ligne locale : aller-retour, et le pull n’efface jamais le taux '
      'exact', () {
    const line = PaymentTenderLocalModel(
      id: 't1',
      clientUuid: 't1',
      paymentId: 'p1',
      amountInCents: 3000,
      currency: 'USD',
      rateMicros: 351,
      pivotCurrency: 'CDF',
      roundingInCents: -20000,
      rateText: '0.000350877193',
    );
    final reread = PaymentTenderLocalModel.fromMap(line.toMap());
    expect(reread.roundingInCents, -20000);
    expect(reread.rateText, '0.000350877193');
    expect(reread.isIdentity, isFalse);
    expect(reread.exactRate.toPivot(3000), 8550000);

    const older = PaymentTenderLocalModel(
      id: 't2',
      clientUuid: 't2',
      paymentId: 'p1',
      amountInCents: 3000,
      currency: 'USD',
      pivotCurrency: 'USD',
    );
    expect(older.toPullPatch().containsKey('rate_text'), isFalse);
    expect(PaymentTenderLocalModel.fromMap(older.toMap()).rateText, isNull);
  });

  test('fil : le nombre v1 reste un nombre, le taux exact part en chaîne', () {
    const v1 = PaymentTenderInput(
      id: 't1',
      amountInCents: 5000010,
      currency: 'CDF',
      rateMicros: 1666670000,
      pivotCurrency: 'USD',
    );
    expect(v1.toJson()['rate'], 1666.67);
    expect(v1.toJson().containsKey('roundingInCents'), isFalse);

    final exact = PaymentTenderInput.fromJson({
      'id': 't2',
      'amountInCents': 3000,
      'currency': 'USD',
      'rate': '0.000350877193',
      'pivotCurrency': 'CDF',
      'roundingInCents': -20000,
    });
    expect(exact.rateText, '0.000350877193');
    expect(exact.rateMicros, 351);
    expect(exact.roundingInCents, -20000);
    expect(exact.toJson()['rate'], '0.000350877193');
  });

  test('pull : le taux inverse descendu en nombre garde ses 12 décimales', () {
    final dto = PaymentPullTenderDto.fromJson({
      'id': 't1',
      'amountInCents': 3000,
      'currency': 'USD',
      'rate': 0.000350877193,
      'pivotCurrency': 'CDF',
      'roundingInCents': 1500,
    });
    final line = dto.toLocalModel(paymentId: 'p1');
    expect(line.rateText, '0.000350877193');
    expect(line.roundingInCents, 1500);

    final plain = PaymentPullTenderDto.fromJson({
      'id': 't2',
      'amountInCents': 9400000,
      'currency': 'CDF',
      'rate': 2850,
      'pivotCurrency': 'USD',
    }).toLocalModel(paymentId: 'p1');
    expect(plain.rateText, isNull);
    expect(plain.rateMicros, 2850000000);
    expect(plain.roundingInCents, 0);
  });
}
