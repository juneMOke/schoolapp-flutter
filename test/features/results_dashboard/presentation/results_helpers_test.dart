import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_dashboard_address.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_time_choices.dart';

import '../fixtures/results_fixtures.dart';

void main() {
  group('listes de temps', () {
    test('trimestres : le groupe de la cible, puis ses périodes', () {
      final t = ResultsTimeChoices.of(schoolDashboard());
      expect(t.kind, ResultsTimeKind.trimester);
      expect(t.firstSelected!.cibleKey, 'TRIMESTER:PERIODE:2');
      expect(t.second.map((o) => o.cibleKey), [
        'TRIMESTER:PERIODE:2',
        'TRIMESTER:SOUS_PERIODE:3',
        'TRIMESTER:SOUS_PERIODE:4',
      ]);
      expect(t.second.first.whole, isTrue);
      expect(t.secondSelected!.cibleKey, 'TRIMESTER:SOUS_PERIODE:4');
      expect(t.first.last.cibleKey, 'ANNEE');
    });

    test('une période à venir est listée mais pas sélectionnable', () {
      final dashboard = schoolDashboard();
      final t = ResultsTimeChoices.of(dashboard);
      final third = t.first.firstWhere(
        (o) => o.cibleKey == 'TRIMESTER:PERIODE:3',
      );
      expect(third.selectable, isTrue);
      expect(
        dashboard.entete.option('TRIMESTER:SOUS_PERIODE:6')!.selectable,
        isFalse,
      );
    });

    test('choisir un groupe ouvre sur sa dernière période close, sinon '
        'sa période en cours', () {
      final d = schoolDashboard();
      expect(
        ResultsTimeChoices.defaultFor(d, 'TRIMESTER:PERIODE:2'),
        'TRIMESTER:SOUS_PERIODE:4',
      );
      expect(
        ResultsTimeChoices.defaultFor(d, 'TRIMESTER:PERIODE:3'),
        'TRIMESTER:SOUS_PERIODE:5',
      );
    });

    test('étapes : une seule liste, à plat, l’année en dernier', () {
      final t = ResultsTimeChoices.of(cplDashboard());
      expect(t.kind, ResultsTimeKind.etape);
      expect(t.single, isTrue);
      expect(t.first.map((o) => o.cibleKey).last, 'ANNEE');
      expect(t.firstSelected!.cibleKey, 'ETAPE:SOUS_PERIODE:2');
      expect(
        t.first
            .firstWhere((o) => o.cibleKey == 'ETAPE:SOUS_PERIODE:4')
            .selectable,
        isFalse,
      );
    });

    test('rythme mixte à l’école : l’année seule', () {
      final t = ResultsTimeChoices.of(mixedDashboard());
      expect(t.kind, ResultsTimeKind.year);
      expect(t.first.single.cibleKey, 'ANNEE');
      expect(t.single, isTrue);
    });
  });

  group('adresse', () {
    test('aller-retour d’une question', () {
      const address = ResultsDashboardAddress(
        question: ResultsQuestion(
          cibleKey: 'TRIMESTER:SOUS_PERIODE:4',
          scope: ResultsScope.level,
          scopeId: '22222222-2222-2222-2222-222222222222',
        ),
      );
      final params = address.toParams();
      expect(params['perimetre'], 'niveau');
      expect(ResultsDashboardAddress.fromParams(params), address);
    });

    test('un ancien lien du palmarès intégré rouvre sa classe', () {
      final address = ResultsDashboardAddress.fromParams(const {
        'vue': 'palmares',
        'palmares': 'TRIMESTER:PERIODE:2',
        'classe': '22222222-2222-2222-2222-222222222222',
      });
      expect(
        address.legacyPalmares,
        const ResultsQuestion(
          cibleKey: 'TRIMESTER:PERIODE:2',
          scope: ResultsScope.classroom,
          scopeId: '22222222-2222-2222-2222-222222222222',
        ),
      );
    });

    test('la liste de l’école d’un ancien lien rouvre le périmètre', () {
      final address = ResultsDashboardAddress.fromParams(const {
        'vue': 'palmares',
        'liste': 'ecole',
        'cible': 'TRIMESTER:PERIODE:1',
      });
      expect(address.legacyPalmares?.scope, ResultsScope.school);
      expect(address.legacyPalmares?.cibleKey, 'TRIMESTER:PERIODE:1');
    });

    test('l’ouverture nue est l’école, cible du serveur', () {
      final address = ResultsDashboardAddress.fromParams(const {});
      expect(address.question, ResultsQuestion.opening);
      expect(
        const ResultsDashboardAddress().toParams().values.whereType<String>(),
        isEmpty,
      );
    });

    test('une adresse retouchée retombe sur le défaut', () {
      final address = ResultsDashboardAddress.fromParams(const {
        'cible': 'x; drop',
        'perimetre': 'classe',
        'id': 'pas-un-uuid',
      });
      expect(address.question, ResultsQuestion.opening);
    });
  });
}
