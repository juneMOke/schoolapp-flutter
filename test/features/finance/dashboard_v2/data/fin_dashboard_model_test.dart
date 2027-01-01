import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/data/models/fin_dashboard_parts_model.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(
          File(
            'test/fixtures/finance/dashboard_v2/fin_dashboard_response.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

void main() {
  group('nullabilité servie par le back B3', () {
    test(
      'sans comparaison ni taux : rien ne casse, rien ne vaut 0 % (C3, C4)',
      () {
        final json = _fixture()
          ..['comparison'] = null
          ..['equivalent'] = null;
        for (final t in (json['tills'] as List).cast<Map<String, dynamic>>()) {
          t['trend'] = null;
        }
        final h = json['highlights'] as Map<String, dynamic>;
        h['currencyShare'] = {'usdPercent': null};
        h['methodShare'] = {'cashPercent': null, 'mobileMoneyCount': 3};

        final d = FinDashboardModel.fromJson(json).toEntity();

        expect(d.comparison, isNull);
        expect(d.equivalent, isNull);
        expect(d.till('USD').trend.percent, isNull);
        expect(d.highlights.usdSharePercent, isNull);
        expect(d.highlights.cashSharePercent, isNull);
        expect(d.highlights.mobileMoneyCount, 3);
      },
    );

    test(
      'une plage comparée sans perception : pourcentage nul, montant 0 (C3)',
      () {
        final json = _fixture();
        (json['tills'] as List).first['trend'] = {
          'percent': null,
          'previousAmountInCents': 0,
        };
        final till = FinDashboardModel.fromJson(json).toEntity().till('USD');
        expect(till.trend.percent, isNull);
        expect(till.trend.previousInCents, 0);
      },
    );

    test('la part non ventilée se reconnaît (C6)', () {
      final json = _fixture();
      final usd = ((json['byFeeItem'] as List).first as Map)['items'] as List;
      usd.add({
        'feeItemId': null,
        'feeCode': null,
        'name': 'Non ventilé',
        'amountInCents': 100,
        'sharePercent': 0,
        'receiptCount': 1,
        'studentCount': 1,
      });
      usd.add({
        'feeItemId': null,
        'feeCode': 'TRANSPORT',
        'name': 'Transport',
        'amountInCents': 50,
        'sharePercent': 0,
        'receiptCount': 1,
        'studentCount': 1,
      });
      final items = FinDashboardModel.fromJson(
        json,
      ).toEntity().byFeeItem['USD']!;
      expect(
        items.where((i) => i.isUnallocated).single.amount.amountInCents,
        100,
      );
      // Une créance sans frais garde sa nature : ce n'est pas un reste.
      expect(items.last.isUnallocated, isFalse);
    });
  });

  group('vecteurs V3 (frais réglés croisés)', () {
    // La tablette ne calcule pas ce bloc : elle lit `feesSettled` du serveur.
    // Les `rows` du vecteur sont la forme servie ; on vérifie qu'elles se
    // lisent sans perte ni réordonnancement.
    final vectors =
        jsonDecode(
              File(
                'test/fixtures/finance/v2/fees-settled-vectors.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    for (final v in (vectors['cases'] as List).cast<Map<String, dynamic>>()) {
      test(v['name'], () {
        final rows = (v['rows'] as List).cast<Map<String, dynamic>>();
        final read = [
          for (final r in rows) FinFeesSettledModel.fromJson(r).toEntity(),
        ];
        expect(read, [
          for (final r in rows)
            FinFeesSettled(
              currency: r['currency'] as String,
              collectedInCents: r['collectedInCents'] as int,
              leftForOtherInCents: r['leftForOtherInCents'] as int,
              settledWithOtherInCents: r['settledWithOtherInCents'] as int,
              settledInCents: r['settledInCents'] as int,
            ),
        ]);
      });
    }
  });
}
