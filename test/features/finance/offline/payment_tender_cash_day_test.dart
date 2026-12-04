import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/payment_tender_local_model.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_models.dart';

/// FAC-05 — la journée de caisse d'une ligne d'encaissement, du fil à la base.
void main() {
  Map<String, dynamic> wire([Map<String, dynamic> extra = const {}]) => {
    'id': 't-1',
    'amountInCents': 11500000,
    'currency': 'CDF',
    'rate': 2300.0,
    'pivotCurrency': 'USD',
    ...extra,
  };

  test('ligne en caisse : journée connue, gardée telle quelle', () {
    final model = PaymentPullTenderDto.fromJson(
      wire({'cashDay': '2026-11-28', 'afterClosure': false}),
    ).toLocalModel(paymentId: 'p');
    final back = PaymentTenderLocalModel.fromMap(model.toMap());
    expect(back.cashDayKnown, isTrue);
    expect(back.cashDay, '2026-11-28');
    expect(back.afterClosure, isFalse);
  });

  test('null écrit par le serveur : connue, hors caisse', () {
    final model = PaymentPullTenderDto.fromJson(
      wire({'cashDay': null, 'afterClosure': null}),
    ).toLocalModel(paymentId: 'p');
    final back = PaymentTenderLocalModel.fromMap(model.toMap());
    expect(back.cashDayKnown, isTrue);
    expect(back.cashDay, isNull);
    expect(back.afterClosure, isNull);
  });

  test('serveur plus ancien, sans la clé : journée inconnue', () {
    final model = PaymentPullTenderDto.fromJson(
      wire(),
    ).toLocalModel(paymentId: 'p');
    expect(model.cashDayKnown, isFalse);
    expect(model.toPullPatch()['cash_day_known'], 0);
  });

  test('arrivée après clôture : la journée ouverte suivante', () {
    final model = PaymentPullTenderDto.fromJson(
      wire({'cashDay': '2026-11-29', 'afterClosure': true}),
    ).toLocalModel(paymentId: 'p');
    expect(model.toPullPatch()['after_closure'], 1);
  });
}
