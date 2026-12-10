import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/pages/v2/recovery_dashboard_address.dart';

void main() {
  test("l'adresse garde frais, périmètre, règle, montant, onglet, recherche, "
      'seuil et frais du classement (A1)', () {
    const address = RecoveryDashboardAddress(
      feeCodes: ['TUITION', 'BOOKS'],
      scope: RecoveryScopeKind.classroom,
      scopeId: 'c-7',
      rankingFeeCode: 'BOOKS',
      rule: RecoveryRuleKind.atLeast,
      thresholdInCents: 15000,
      tab: RecoveryTab.inOrder,
      search: 'kab',
      unmanageableBelow: 75,
    );
    final query = {
      for (final e in address.toQueryParameters().entries)
        if (e.value != null) e.key: e.value!,
    };
    expect(RecoveryDashboardAddress.fromQueryParameters(query), address);
  });

  test('chaque règle a son nom dans l’adresse et y revient (v3 comprise)', () {
    for (final rule in RecoveryRuleKind.values) {
      final address = RecoveryDashboardAddress(
        feeCodes: const ['TUITION'],
        rule: rule,
      );
      final query = {
        for (final e in address.toQueryParameters().entries)
          if (e.value != null) e.key: e.value!,
      };
      expect(
        RecoveryDashboardAddress.fromQueryParameters(query)?.rule,
        rule,
        reason: rule.wire,
      );
    }
    expect(
      const RecoveryDashboardAddress(
        feeCodes: ['TUITION'],
        rule: RecoveryRuleKind.exigibleSettled,
      ).toQueryParameters()['regle'],
      'tout-echu',
    );
  });

  test('les défauts ne s’écrivent pas dans l’adresse', () {
    final query = const RecoveryDashboardAddress(
      feeCodes: ['TUITION'],
    ).toQueryParameters();
    expect(
      {
        for (final e in query.entries)
          if (e.value != null) e.key: e.value,
      },
      {'frais': 'TUITION'},
    );
  });

  test('sans frais, pas de question ; un seuil hors bornes revient à 60', () {
    expect(
      RecoveryDashboardAddress.fromQueryParameters({'regle': 'x'}),
      isNull,
    );
    final a = RecoveryDashboardAddress.fromQueryParameters({
      'frais': 'TUITION',
      'seuil': '95',
      'perimetre': 'nimporte',
    })!;
    expect(a.unmanageableBelow, 60);
    expect(a.scope, RecoveryScopeKind.school);
    expect(
      RecoveryDashboardAddress.fromQueryParameters({
        'frais': 'TUITION',
        'seuil': '47',
      })!.unmanageableBelow,
      45,
    );
  });

  test('une année passée vit dans l’adresse, au périmètre de l’école (v3)', () {
    const address = RecoveryDashboardAddress(
      feeCodes: ['TUITION'],
      scope: RecoveryScopeKind.classroom,
      scopeId: 'c-7',
      pastYearId: 'ay-prev',
    );
    expect(address.toQueryParameters()['annee'], 'ay-prev');
    final back = RecoveryDashboardAddress.fromQueryParameters({
      'frais': 'TUITION',
      'annee': 'ay-prev',
    })!;
    expect(back.pastYearId, 'ay-prev');
    expect(back.isPastYear, isTrue);
    final school = address.pastYearPerimeter();
    expect(school.scope, RecoveryScopeKind.school);
    expect(school.scopeId, isNull);
    expect(school.copyWith(pastYearId: null).isPastYear, isFalse);
  });
}
