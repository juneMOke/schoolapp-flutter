import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/models/payment_local_model.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_push_request_models.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// FAC-11 — doublon entre tablettes : la tablette dit qui elle est, et garde
/// ce que le serveur soupçonne.
void main() {
  Map<String, dynamic> delta([Map<String, dynamic> extra = const {}]) => {
    'id': 'p-1',
    'studentId': 's',
    'paidAt': '2026-12-03T09:00:00Z',
    ...extra,
  };

  test('le delta pose le doublon, et l efface une fois tranché', () {
    final suspected = PaymentDto.fromJson(
      delta({'possibleDuplicateOf': 'p-2'}),
    ).toLocalModel(0).toPullPatch();
    expect(suspected['possible_duplicate_of'], 'p-2');

    final resolved = PaymentDto.fromJson(
      delta({'possibleDuplicateOf': null}),
    ).toLocalModel(0).toPullPatch();
    expect(resolved.containsKey('possible_duplicate_of'), isTrue);
    expect(resolved['possible_duplicate_of'], isNull);
  });

  test('un serveur plus ancien, sans la clé, n efface rien', () {
    final patch = PaymentDto.fromJson(delta()).toLocalModel(0).toPullPatch();
    expect(patch.containsKey('possible_duplicate_of'), isFalse);
  });

  test('relu de la base', () {
    final model = PaymentLocalModel.fromMap({
      ...PaymentDto.fromJson(
        delta({'possibleDuplicateOf': 'p-2'}),
      ).toLocalModel(0).toMap(),
    });
    expect(model.possibleDuplicateOf, 'p-2');
    expect(model.toEntity().possibleDuplicateOf, 'p-2');
  });

  test('le versement poussé porte l identifiant de la tablette', () {
    const input = PaymentInput(
      id: 'p-1',
      studentId: 's',
      amounts: MoneyBag.empty,
      paidAt: '2026-12-03T09:00:00Z',
      deviceId: 'dev-1',
    );
    expect(input.toJson()['deviceId'], 'dev-1');
    expect(PaymentInput.fromJson(input.toJson()).deviceId, 'dev-1');
    expect(
      const PaymentInput(
        id: 'p-1',
        studentId: 's',
        amounts: MoneyBag.empty,
        paidAt: '2026-12-03T09:00:00Z',
      ).toJson().containsKey('deviceId'),
      isFalse,
    );
  });
}
