import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

import '../fixtures/results_fixtures.dart';

void main() {
  group('page', () {
    test('lit l’en-tête, la frise et les chiffres clés', () {
      final d = schoolDashboard();
      expect(d.entete.cibleKey, 'TRIMESTER:SOUS_PERIODE:4');
      expect(d.entete.scope, ResultsScope.school);
      expect(d.entete.elevesClasses, 160);
      expect(d.entete.seuil, 50);
      expect(d.frises.single.groupes, hasLength(3));
      expect(
        d.caseOf('TRIMESTER:SOUS_PERIODE:6')!.statut,
        ResultsStatut.aVenir,
      );
      expect(d.caseOf('TRIMESTER:SOUS_PERIODE:6')!.moyenne, isNull);
      expect(d.chiffresCles.comparaison!.code, 'P3');
      expect(d.chiffresCles.comparaison!.moyenneDeltaPts, -2.1);
      expect(d.repartition[2].procheReussite, isTrue);
      expect(d.meilleurs, hasLength(11), reason: 'ex æquo au 10e rang');
      expect(d.aSurveiller.enBaisse, 3);
      expect(d.aSurveiller.depuis, 'P3');
      expect(d.detail.kind, ResultsDetailKind.level);
    });

    test('CPL : un seul groupe sans libellé ni statut, à plat', () {
      final d = cplDashboard();
      final frise = d.frises.single;
      expect(frise.rythme, ResultsRythme.etape);
      expect(frise.isFlat, isTrue);
      expect(frise.groupes.single.cibleKey, isNull);
      expect(frise.groupes.single.statut, isNull);
      expect(frise.cases.map((c) => c.code), ['E1', 'E2', 'E3', 'E4']);
      expect(d.detail.kind, ResultsDetailKind.course);
      expect(d.detail.groupes.single.lignes.single.max, 40);
    });

    test('rythme mixte : séries école sans points, évolution par cycle', () {
      final d = mixedDashboard();
      expect(d.entete.rythmesMixtes, isTrue);
      expect(d.entete.saisieCibleKey, isNull);
      expect(d.frises, hasLength(2));
      expect(d.evolution.series.single.points, isNull);
      expect(d.evolution.drawn.map((s) => s.libelle), [
        'Primaire',
        'Secondaire',
      ]);
      expect(d.aSurveiller.enBaisse, isNull);
      expect(d.chiffresCles.comparaison, isNull);
    });

    test('un champ obligatoire absent est une erreur, pas un zéro', () {
      final raw = resultsJson('dashboard_school')! as Map<String, dynamic>;
      (raw['entete'] as Map<String, dynamic>).remove('cibleKey');
      expect(
        () => ResultsDashboardWire.dashboard(raw),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('clôture', () {
    test('lit la ligne, la préparation et l’historique', () {
      final board = closureBoard();
      final line = board.lignes.single;
      expect(line.code, 'P5');
      expect(line.elevesSansNote, 12);
      expect(line.lateClasses.map((c) => c.classe), ['5e A']);
      expect(line.rouvrable!.code, 'P4');
      expect(line.tacheEnCoursId, isNull);
      expect(board.historique.first.geste, ResultsClosureGesture.cloture);
      expect(board.historique.last.motif, isNotNull);
    });

    test('la tâche : compteurs et classes refusées', () {
      final task = closureTask();
      expect(task.statut, ResultsTaskStatut.enCours);
      expect(task.faites, 14);
      expect(task.refused.single.erreur!.code, 'STAGE_PREVIOUS_OPEN');
    });

    test('la liste : un non classé garde place et pourcentage nuls', () {
      final page = studentsPage();
      expect(page.comparaisonLibelle, 'P3');
      expect(page.eleves.last.place, isNull);
      expect(page.eleves.last.pourcentage, isNull);
      expect(page.eleves.first.deltaPts, -14.35);
    });

    test('les meilleurs de l’école, par cycle et par niveau', () {
      final leaders = schoolLeaders();
      expect(leaders.ecole, hasLength(3));
      expect(leaders.parCycle.single.eleves, hasLength(2));
      expect(leaders.parNiveau.single.libelle, '6e primaire');
    });
  });
}
