import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_address.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_landmarks.dart';

import '../fixtures/class_results_rich.dart';

void main() {
  group('ClassResultsAddress', () {
    test('aller-retour par l’adresse', () {
      final address = ClassResultsAddress(
        classroomId: classroomId,
        cibleKey: t2,
        studentId: studentIdOf(2),
        filters: const ClassResultsFilters(
          tab: ClassResultsTab.courses,
          outcome: ClassResultsOutcome.fail,
          gender: ClassResultsGender.girls,
          bucket: '40-49',
        ),
      );
      final back = ClassResultsAddress.fromParams(address.toParams());
      expect(back, address);
    });

    test('une valeur douteuse retombe sur le défaut', () {
      final back = ClassResultsAddress.fromParams({
        'classe': 'pas-un-uuid',
        'cible': t2,
        'eleve': studentIdOf(2),
        'filtre': 'n/importe',
        'tranche': '<script>',
      });
      expect(back.classroomId, isNull);
      // Sans classe, ni cible ni élève.
      expect(back.cibleKey, isNull);
      expect(back.studentId, isNull);
      expect(back.filters, const ClassResultsFilters());
    });

    test('les défauts ne s’écrivent pas', () {
      final params = const ClassResultsAddress(
        classroomId: classroomId,
      ).toParams();
      expect(params['vue'], isNull);
      expect(params['filtre'], isNull);
      expect(params['genre'], isNull);
    });
  });

  group('ClassResultsFilters', () {
    final page = richClassResults();

    test('les non classés toujours en fin', () {
      final rows = const ClassResultsFilters(
        sort: ClassResultsSort(key: ClassResultsSort.name),
      ).apply(page);
      expect(rows.last.nonClasse, isTrue);
    });

    test('Réussite / Échec / Non classés', () {
      expect(
        const ClassResultsFilters(
          outcome: ClassResultsOutcome.pass,
        ).apply(page).length,
        6,
      );
      expect(
        const ClassResultsFilters(
          outcome: ClassResultsOutcome.fail,
        ).apply(page).length,
        4,
      );
      expect(
        const ClassResultsFilters(
          outcome: ClassResultsOutcome.unranked,
        ).apply(page).single.nonClasse,
        isTrue,
      );
    });

    test('Filles et recherche sans accents', () {
      final girls = const ClassResultsFilters(
        gender: ClassResultsGender.girls,
      ).apply(page);
      expect(girls.length, 6);
      final found = const ClassResultsFilters(query: 'moise').apply(page);
      expect(found.single.identite.prenom, 'Moïse');
    });

    test('la tranche 40-49 garde ses quatre élèves', () {
      final rows = const ClassResultsFilters(bucket: '40-49').apply(page);
      expect(rows.map((s) => s.pourcentage), [49.0, 48.0, 44.0, 41.0]);
    });

    test('trier une colonne : du plus haut au plus bas, vide en fin', () {
      final rows = ClassResultsFilters(
        sort: const ClassResultsSort().toggled('TRIMESTER:SOUS_PERIODE:3'),
      ).apply(page);
      expect(rows.first.place, 1);
      expect(rows.last.nonClasse, isTrue);
    });
  });

  group('ClassResultsLandmarks', () {
    test('meilleure, plus basse, progression et baisse', () {
      final marks = ClassResultsLandmarks.of(richClassResults());
      expect(marks.best!.student!.identite.nom, 'TSHALA');
      expect(marks.lowest!.value, 41.0);
      expect(marks.rise!.value, 5.0);
      expect(marks.drop!.value, -1.0);
      expect(marks.bestCourse!.course!.ligneBaremeId, 'lb-eps');
      expect(marks.weakestCourse!.course!.ligneBaremeId, 'lb-math');
    });
  });
}
