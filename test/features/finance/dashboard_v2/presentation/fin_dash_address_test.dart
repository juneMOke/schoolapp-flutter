import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_page.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_targets.dart';

FinDashAddress _round(FinDashAddress a) =>
    FinDashAddress.fromParams(a.toParams().map((k, v) => MapEntry(k, v)));

void main() {
  group('adresse', () {
    test('le défaut est la vue d ensemble, année scolaire, sans paramètre', () {
      const a = FinDashAddress();
      expect(a.toParams().values.whereType<String>(), isEmpty);
      expect(FinDashAddress.fromParams(const {}), a);
    });

    test('aller-retour d un journal filtré', () {
      final a = FinDashAddress(
        view: FinDashView.journal,
        window: FinDashWindow.custom(
          DateTime(2026, 9, 1),
          DateTime(2026, 9, 5),
        ),
        filter: const FinJournalFilter(
          status: FinJournalStatus.noReason,
          method: FinPaymentMethod.mobileMoney,
          query: 'ilunga',
          currency: 'CDF',
          classroomId: FinJournalFilter.unassignedClassroom,
          feeItemId: 'fee-1',
        ),
        pageIndex: 2,
      );
      final params = a.toParams();
      expect(params['onglet'], 'journal');
      expect(params['periode'], 'periode');
      expect(params['du'], '2026-09-01');
      expect(params['statut'], 'sans-motif');
      expect(params['moyen'], 'mobile-money');
      expect(params['classe'], 'non-affectes');
      expect(params['page'], '3');
      expect(_round(a), a);
    });

    test('des valeurs trafiquées retombent sur le défaut', () {
      final a = FinDashAddress.fromParams(const {
        'onglet': 'inconnu',
        'periode': 'periode',
        'du': '2026-13-45',
        'au': 'demain',
        'statut': 'tous',
        'devise': 'EUR',
        'classe': 'pas-un-uuid',
        'rubrique': '<script>',
        'page': '-4',
      });
      expect(a.view, FinDashView.overview);
      expect(a.window, FinDashWindow.schoolYear);
      expect(a.filter.status, FinJournalStatus.all);
      expect(a.filter.currency, isNull);
      expect(a.filter.classroomId, isNull);
      expect(a.filter.feeItemId, isNull);
      expect(a.pageIndex, 0);
    });

    test('une période trop longue retombe sur l année scolaire', () {
      final a = FinDashAddress.fromParams(const {
        'periode': 'periode',
        'du': '2020-01-01',
        'au': '2026-09-05',
      });
      expect(a.window, FinDashWindow.schoolYear);
    });

    test('la nature ne vaut que sans rubrique', () {
      final a = FinDashAddress.fromParams(const {'nature': 'minerval'});
      expect(a.filter.feeCode, 'MINERVAL');
      final b = FinDashAddress.fromParams(const {
        'nature': 'MINERVAL',
        'rubrique': 'fee-1',
      });
      expect(b.filter.feeCode, isNull);
      expect(b.filter.feeItemId, 'fee-1');
    });
  });

  group('renvois vers le journal (I2-I5)', () {
    const a = FinDashAddress(pageIndex: 3);

    test('tuile de caisse : valides de la devise, page 1', () {
      final n = FinDashTargets.till(a, 'USD');
      expect(n.view, FinDashView.journal);
      expect(n.filter.status, FinJournalStatus.valid);
      expect(n.filter.currency, 'USD');
      expect(n.pageIndex, 0);
    });

    test('tuile mobile money : method=MOBILE_MONEY', () {
      final n = FinDashTargets.mobileMoney(a);
      expect(n.filter.method, FinPaymentMethod.mobileMoney);
      expect(n.filter.toQuery()['method'], 'MOBILE_MONEY');
    });

    test('barre hebdomadaire : sept jours de cette caisse', () {
      final n = FinDashTargets.day(
        a,
        'CDF',
        DateTime(2026, 8, 31, 10),
        FinRhythmStep.week,
      );
      expect(n.window.from, DateTime(2026, 8, 31));
      expect(n.window.to, DateTime(2026, 9, 6));
      expect(n.filter.currency, 'CDF');
    });

    test('barre du jour : la journée seule', () {
      final n = FinDashTargets.day(
        a,
        'USD',
        DateTime(2026, 9, 5),
        FinRhythmStep.day,
      );
      expect(n.window.from, n.window.to);
    });

    test('rubrique : son frais, sinon sa nature', () {
      const withId = FinFeeItemShare(
        feeItemId: 'fee-1',
        feeCode: 'MINERVAL',
        name: 'Minerval',
        amount: Money(100, 'USD'),
        sharePercent: 10,
        receiptCount: 1,
        studentCount: 1,
      );
      expect(FinDashTargets.feeItem(a, 'USD', withId).filter.feeCode, isNull);
      const withoutId = FinFeeItemShare(
        feeCode: 'MINERVAL',
        name: 'Minerval',
        amount: Money(100, 'USD'),
        sharePercent: 10,
        receiptCount: 1,
        studentCount: 1,
      );
      final n = FinDashTargets.feeItem(a, 'USD', withoutId);
      expect(n.filter.feeCode, 'MINERVAL');
      expect(n.filter.status, FinJournalStatus.valid);
    });
  });
}
