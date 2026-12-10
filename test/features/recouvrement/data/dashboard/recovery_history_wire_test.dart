import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/recouvrement/data/dashboard/recovery_dashboard_wire.dart';
import 'package:school_app_flutter/features/recouvrement/data/dashboard/recovery_history_wire.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/v2/recovery_dashboard_address.dart';

import '../../fixtures/recovery_fixtures.dart';

/// Recouvrement v3, lot 4 : arriérés, effectif critique, courbe et ordre des
/// classes.
void main() {
  test('arriérés des années antérieures et verdict critique du serveur', () {
    final json = recoveryDashboardJson();
    json['priorArrears'] = [
      {'currency': 'USD', 'outstandingInCents': 125000, 'students': 4},
    ];
    final sim = json['simulation'] as Map;
    final row = (sim['rows'] as List).first as Map;
    row['critical'] = true;

    final d = RecoveryDashboardWire.dashboardFromJson(json);

    expect(d.priorArrears, const [
      RecoveryPriorArrear(
        currency: 'USD',
        outstandingInCents: 125000,
        students: 4,
      ),
    ]);
    expect(d.simulation.rows.first.critical, isTrue);
  });

  test("une photo d'avant le lot 4 : ni arriérés ni verdict", () {
    final d = RecoveryDashboardWire.dashboardFromJson(recoveryDashboardJson());
    expect(d.priorArrears, isEmpty);
    expect(d.simulation.rows.first.critical, isNull);
  });

  test('la courbe : pas, points, devises à zéro et taux absent', () {
    final e = RecoveryHistoryWire.evolutionFromJson({
      'asOf': '2026-12-09',
      'granularity': 'MONTH',
      'points': [
        {
          'periodEnd': '2026-09-30',
          'currencies': [
            {
              'currency': 'USD',
              'dueInCents': 0,
              'paidInCents': 0,
              'ratePercent': null,
            },
            {
              'currency': 'CDF',
              'dueInCents': 1000,
              'paidInCents': 250,
              'ratePercent': 25,
            },
          ],
        },
      ],
    });
    expect(e.asOf, DateTime(2026, 12, 9));
    expect(e.granularity, RecoveryEvolutionGranularity.month);
    expect(e.points.single.periodEnd, DateTime(2026, 9, 30));
    expect(e.points.single.currencies.first.ratePercent, isNull);
    expect(e.points.single.currencies.last.ratePercent, 25);
    expect(e.currencies, ['USD', 'CDF']);
  });

  group('la pièce', () {
    const question = RecoveryQuestion(feeCodes: ['TUITION']);

    test('ordre des classes et seuil critique, le seuil sous marked', () {
      const q = RecoveryStudentsQuery(
        question: question,
        marked: true,
        academicYearId: 'y1',
        classOrder: RecoveryClassOrder.outstanding,
        criticalBelowPercent: 60,
      );
      final export = q.toExportParameters();
      expect(export['classOrder'], 'OUTSTANDING');
      expect(export['criticalBelowPercent'], 60);
      expect(export['academicYearId'], 'y1');
      // La liste ne les porte pas.
      expect(q.toQueryParameters().containsKey('classOrder'), isFalse);
      expect(
        q.toQueryParameters().containsKey('criticalBelowPercent'),
        isFalse,
      );
    });

    test('sans marked, pas de seuil ; par taux, pas d\'ordre', () {
      const q = RecoveryStudentsQuery(
        question: question,
        criticalBelowPercent: 60,
      );
      final export = q.toExportParameters();
      expect(export.containsKey('criticalBelowPercent'), isFalse);
      expect(export.containsKey('classOrder'), isFalse);
    });
  });

  test("l'adresse garde l'ordre « reste dû »", () {
    const a = RecoveryDashboardAddress(
      feeCodes: ['TUITION'],
      classOrder: RecoveryClassOrder.outstanding,
    );
    final params = a.toQueryParameters();
    expect(params['ordre'], 'reste');
    expect(
      RecoveryDashboardAddress.fromQueryParameters({
        for (final e in params.entries)
          if (e.value != null) e.key: e.value!,
      }),
      a,
    );
  });
}
