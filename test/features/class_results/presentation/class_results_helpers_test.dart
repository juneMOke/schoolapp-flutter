import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/class_results/data/wire/class_results_wire.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_address.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_landmarks.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';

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
          outcome: ClassResultsOutcome.rising,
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
    });
  });

  group('ClassResultsFilters', () {
    final page = richClassResults();
    List<ClassResultsStudent> rows(ClassResultsOutcome o) =>
        ClassResultsFilters(outcome: o).apply(page);

    test('les non classés toujours en fin', () {
      final all = rows(ClassResultsOutcome.all);
      expect(all, hasLength(11));
      expect(all.last.nonClasse, isTrue);
    });

    test('chaque filtre garde les siens, et son nombre dit la liste', () {
      expect(rows(ClassResultsOutcome.support).map((s) => s.pourcentage), [
        49.0,
        48.0,
        44.0,
        41.0,
      ]);
      expect(rows(ClassResultsOutcome.rising), hasLength(9));
      expect(rows(ClassResultsOutcome.falling).single.place, 10);
      expect(rows(ClassResultsOutcome.unranked).single.nonClasse, isTrue);
      for (final o in ClassResultsOutcome.values) {
        expect(ClassResultsFilters.count(o, page), rows(o).length);
      }
    });

    test('sans étape précédente, un filtre « En progrès » vaut « Tous »', () {
      final json = richClassResultsJson();
      (json['entete'] as Map)['comparaison'] = null;
      final first = ClassResultsWire.classResults(json);
      const rising = ClassResultsFilters(outcome: ClassResultsOutcome.rising);
      expect(ClassResultsFilters.offered(first), [
        ClassResultsOutcome.all,
        ClassResultsOutcome.support,
        ClassResultsOutcome.unranked,
      ]);
      expect(rising.apply(first), hasLength(11));
    });

    test('recherche sans accents', () {
      final found = const ClassResultsFilters(query: 'moise').apply(page);
      expect(found.single.identite.prenom, 'Moïse');
    });
  });

  test('repères : progression, baisse, plus proche du seuil', () {
    final marks = ClassResultsLandmarks.of(richClassResults());
    expect(marks.rise!.value, 5.0);
    expect(marks.drop!.value, -1.0);
    expect(marks.near!.value, 49.0);
  });

  test('sous le seuil, on arrondit vers le bas', () {
    expect(ClassRankingCells.whole(49.96, 50), '49');
    expect(ClassRankingCells.whole(50.6, 50), '51');
    expect(ClassRankingCells.whole(null, 50), '—');
  });
}
