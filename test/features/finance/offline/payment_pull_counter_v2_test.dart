import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_models.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/finance_pull_models.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';

import '../../offline_full_db.dart';

/// Le pull des versements porte les champs du guichet v2 (`PaymentDelta` :
/// `payerRelationship`, `mobileMoneyOperator`, `externalReference`,
/// `changeGiven`) : ils descendent dans les colonnes v204, et un delta qui
/// les tait n'efface jamais ce que le poste a saisi.
void main() {
  late Database db;
  late FinanceLocalDao dao;

  setUp(() async {
    db = await openFullOfflineDb();
    dao = FinanceLocalDao(db, const IdGenerator(Uuid()));
  });

  tearDown(() async => db.close());

  Map<String, dynamic> delta({Map<String, dynamic> extra = const {}}) => {
    'id': 'pay-1',
    'studentId': 's-1',
    'academicYearId': 'y-1',
    'method': 'CASH',
    'paidAt': '2026-12-18T09:30:00.000Z',
    'allocations': const <Object>[],
    ...extra,
  };

  Future<void> pull(Map<String, dynamic> json) {
    final dto = PaymentDeltaDto.fromJson(json);
    return dao.upsertLedger(payments: [dto.payment.toLocalModel(1000)]);
  }

  Future<Map<String, Object?>> row() async => (await db.query(
    'payments',
    where: 'id = ?',
    whereArgs: ['pay-1'],
  )).single;

  const v2 = {
    'payerRelationship': 'UNCLE',
    'mobileMoneyOperator': 'MPESA',
    'externalReference': 'MP-778',
    'changeGiven': [
      {
        'currency': 'CDF',
        'amountInCents': 150000,
        'cashDay': '2026-12-18',
        'afterClosure': false,
      },
    ],
  };

  test('les quatre champs descendent dans les colonnes v204', () async {
    await pull(delta(extra: v2));

    final r = await row();
    expect(r['payer_relationship'], 'UNCLE');
    expect(r['mobile_money_operator'], 'MPESA');
    expect(r['external_reference'], 'MP-778');
    expect(jsonDecode(r['change_given'] as String), [
      {
        'amountInCents': 150000,
        'currency': 'CDF',
        'cashDay': '2026-12-18',
        'afterClosure': false,
      },
    ]);
  });

  test('relus, ils arrivent jusqu au versement de lecture', () async {
    await pull(delta(extra: v2));

    final payment = PaymentLocalModel.fromMap(await row()).toEntity();
    expect(payment.payerRelationship, PayerRelationship.uncle);
    expect(payment.mobileMoneyOperator, MobileMoneyOperator.mpesa);
    expect(payment.externalReference, 'MP-778');
    expect(payment.changeGiven, [const Money(150000, 'CDF')]);

    final line = PaymentLocalModel.fromMap(await row()).changeLines.single;
    expect(line.cashDay, '2026-12-18');
    expect(line.afterClosure, isFalse);
  });

  test('un delta qui les tait n efface rien', () async {
    await pull(delta(extra: v2));
    // Le même versement redescend sans les champs v2 (serveur plus ancien) :
    // une liste de rendu vide et des clés absentes ne disent rien.
    await pull(delta(extra: {'changeGiven': const <Object>[]}));

    final r = await row();
    expect(r['payer_relationship'], 'UNCLE');
    expect(r['mobile_money_operator'], 'MPESA');
    expect(r['external_reference'], 'MP-778');
    expect(r['change_given'], contains('"cashDay":"2026-12-18"'));
  });

  test('le rendu du serveur complète celui écrit au guichet', () async {
    // Le poste a écrit son rendu sans journée de caisse.
    await db.insert('payments', {
      'id': 'pay-1',
      'client_uuid': 'pay-1',
      'student_id': 's-1',
      'academic_year_id': 'y-1',
      'method': 'CASH',
      'paid_at': '2026-12-18T09:30:00.000Z',
      'sync_status': 'SYNCED',
      'updated_at': 1,
      'payer_relationship': 'SIBLING',
      'change_given': '[{"amountInCents":150000,"currency":"CDF"}]',
    });

    await pull(
      delta(
        extra: {
          'changeGiven': [
            {
              'currency': 'CDF',
              'amountInCents': 150000,
              'cashDay': '2026-12-19',
              'afterClosure': true,
            },
          ],
        },
      ),
    );

    final r = await row();
    // Le lien saisi ici reste : le delta ne le portait pas.
    expect(r['payer_relationship'], 'SIBLING');
    final line = PaymentLocalModel.fromMap(r).changeLines.single;
    expect(line.money, const Money(150000, 'CDF'));
    expect(line.cashDay, '2026-12-19');
    expect(line.afterClosure, isTrue);
  });

  test('une entrée de rendu illisible n emporte pas le versement', () {
    final dto = PaymentDto.fromJson(
      delta(
        extra: {
          'externalReference': '  ',
          'changeGiven': [
            {'currency': 'CDF'},
            {'currency': 'CDF', 'amountInCents': 50000},
          ],
        },
      ),
    );

    expect(dto.externalReference, isNull);
    expect(dto.changeGiven.map((c) => c.money), [const Money(50000, 'CDF')]);
  });
}
