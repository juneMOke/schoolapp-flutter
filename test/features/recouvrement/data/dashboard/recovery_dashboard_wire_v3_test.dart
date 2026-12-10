import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/recouvrement/data/dashboard/recovery_dashboard_wire.dart';

import '../../fixtures/recovery_fixtures.dart';

/// Recouvrement v3, § 1.3 : l'échu restant et le jour du calcul, servis par
/// le serveur et lus tels quels. Une photo hors ligne prise avant la v3 n'a
/// aucun de ces champs : elle doit rester lisible.
void main() {
  group('réponse v3', () {
    test('asOf et échu des chiffres clés, des classes et des règles', () {
      final json = recoveryDashboardJson();
      json['asOf'] = '2026-12-09';
      (json['ruleCounts'] as Map)['EXIGIBLE_SETTLED'] = 401;
      final figures = (json['keyFigures'] as List).first as Map;
      figures['exigibleInCents'] = 4200000;
      final ranking = (json['classRankings'] as List).first as Map;
      final firstClass = (ranking['ranked'] as List).first as Map;
      firstClass['exigibleInCents'] = 150000;

      final d = RecoveryDashboardWire.dashboardFromJson(json);

      expect(d.asOf, DateTime(2026, 12, 9));
      expect(d.ruleCounts.exigibleSettled, 401);
      expect(d.keyFigures.first.exigibleInCents, 4200000);
      expect(
        d.classRankings.first.ranked.first.exigible,
        Money.parse(150000, ranking['currency'] as String),
      );
    });

    test('la liste : asOf et un échu par devise, zéro compris', () {
      final json = recoveryStudentsJson();
      json['asOf'] = '2026-12-09';
      final row = (json['content'] as List).first as Map;
      row['exigible'] = [
        {'currency': 'CDF', 'amountInCents': 0},
        {'currency': 'USD', 'amountInCents': 5000},
      ];

      final page = RecoveryDashboardWire.studentsFromJson(json);

      expect(page.asOf, DateTime(2026, 12, 9));
      expect(page.content.first.exigible, [
        Money.parse(0, 'CDF'),
        Money.parse(5000, 'USD'),
      ]);
    });
  });

  group("photo d'avant la v3", () {
    test('se lit encore, sans rien inventer', () {
      final d = RecoveryDashboardWire.dashboardFromJson(
        recoveryDashboardJson(),
      );
      final page = RecoveryDashboardWire.studentsFromJson(
        recoveryStudentsJson(),
      );

      expect(d.asOf, isNull);
      expect(d.ruleCounts.exigibleSettled, isNull);
      expect(d.keyFigures.first.exigibleInCents, isNull);
      expect(d.classRankings.first.ranked.first.exigible, isNull);
      expect(page.asOf, isNull);
      expect(page.content.first.exigible, isEmpty);
    });
  });
}
