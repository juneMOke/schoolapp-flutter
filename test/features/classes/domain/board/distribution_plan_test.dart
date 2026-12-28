import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/board/distribution_plan.dart';
import 'package:school_app_flutter/features/classes/domain/board/level_distribution_filter.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

import '../../presentation/distribution/distribution_fixtures.dart';

void main() {
  group('LevelFilter', () {
    test('RE1 : chaque niveau est compté une fois', () {
      final counts = LevelCounts.of(schoolBoard);
      expect(counts.of(LevelFilter.toTreat), 3);
      expect(counts.of(LevelFilter.distributed), 1);
      expect(counts.of(LevelFilter.single), 1);
      expect(counts.of(LevelFilter.all), 5);
      expect(counts.unplaced, 47);
    });

    test('un niveau vide ne compte pas', () {
      final empty = level('v', 'Vide', classes: [classroom('va', 'Vide A')]);
      expect(LevelCounts.of(boardOf([empty])).levels, isEmpty);
    });

    test('des inscrits sans aucune classe sont à traiter', () {
      final waiting = level('w', 'W', unplaced: roster('w', girls: 1, boys: 0));
      expect(LevelFilter.of(waiting), LevelFilter.toTreat);
    });

    test('RE14 : une classe unique avec des élèves à placer est à traiter', () {
      final late = level(
        'l',
        'L',
        classes: [classroom('la', 'L A')],
        unplaced: roster('l', girls: 2, boys: 0),
      );
      expect(LevelFilter.of(late), LevelFilter.toTreat);
    });

    test('la valeur de l’adresse se relit', () {
      for (final f in LevelFilter.values) {
        expect(LevelFilter.fromParam(f.param), f);
      }
      expect(LevelFilter.fromParam('x'), isNull);
    });
  });

  group('DistributionPlan', () {
    test('RE2 : 44 élèves dans 2 classes, 12 F 10 G et 11 F 11 G', () {
      final plan = DistributionPlan.of(
        toDistribute,
        MovementKind.distribution,
      )!;
      expect(plan.lines, hasLength(44));
      expect(plan.after['m3a'], const ClassLoad(girls: 12, boys: 10));
      expect(plan.after['m3b'], const ClassLoad(girls: 11, boys: 11));
      expect(plan.lines.every((l) => l.from == null && l.to != null), isTrue);
      expect(plan.classCount, 2);
    });

    test('RE4 : 68 élèves dans 3 classes, un d’écart au plus', () {
      final cteb = level(
        'c7',
        '7ème CTEB',
        cycle: 'CTEB',
        classes: [
          for (final l in 'ABC'.split('')) classroom(l, '7ème CTEB $l'),
        ],
        unplaced: roster('c7', girls: 38, boys: 30),
      );
      final plan = DistributionPlan.of(cteb, MovementKind.distribution)!;
      expect(plan.gapAfter, lessThanOrEqualTo(1));
    });

    test('RE8 : les nouveaux ne déplacent personne', () {
      final plan = DistributionPlan.of(newcomers, MovementKind.autoPlacement)!;
      expect(plan.lines.map((l) => l.studentId).toSet(), {
        for (final s in newcomers.unplaced) s.id,
      });
    });

    test('RE9 : l’écart revient à 1 au plus', () {
      final plan = DistributionPlan.of(uneven, MovementKind.rebalance)!;
      expect(plan.lines, hasLength(6));
      expect(plan.gapAfter, lessThanOrEqualTo(1));
    });

    test('RE10 : déjà au mieux, aucune ligne', () {
      expect(
        DistributionPlan.of(balanced, MovementKind.rebalance)!.lines,
        isEmpty,
      );
    });

    test('RE12 : un élève désactivé n’est jamais déplacé', () {
      final off = student(90, ClassGender.female, suspended: true);
      final withSuspended = level(
        'h1',
        'H1',
        classes: [
          classroom('a', 'H1 A', [...roster('a', girls: 6, boys: 0), off]),
          classroom('b', 'H1 B', roster('b', girls: 1, boys: 0)),
        ],
      );
      final plan = DistributionPlan.of(withSuspended, MovementKind.rebalance)!;
      expect(plan.lines.map((l) => l.studentId), isNot(contains(off.id)));
    });

    test('RE33 : un élève d’un autre genre compte dans l’effectif', () {
      final mixed = level(
        'x',
        'X',
        classes: [classroom('xa', 'X A'), classroom('xb', 'X B')],
        unplaced: roster('x', girls: 1, boys: 1, others: 2),
      );
      final plan = DistributionPlan.of(mixed, MovementKind.distribution)!;
      expect(plan.lines, hasLength(4));
      expect(plan.after.values.fold(0, (s, l) => s + l.others), 2);
    });

    test('un calcul sans objet n’existe pas', () {
      expect(DistributionPlan.of(balanced, MovementKind.distribution), isNull);
      expect(DistributionPlan.of(balanced, MovementKind.autoPlacement), isNull);
      expect(DistributionPlan.of(single, MovementKind.rebalance), isNull);
    });

    test('même niveau, même plan ; un élève de plus, un autre plan', () {
      final plan = DistributionPlan.of(
        toDistribute,
        MovementKind.distribution,
      )!;
      expect(plan.on(toDistribute), plan);
      final more = level(
        'm3',
        '3ème maternelle',
        cycle: 'Maternelle',
        classes: toDistribute.classes,
        unplaced: [...toDistribute.unplaced, student(99, ClassGender.male)],
      );
      expect(plan.on(more), isNot(plan));
    });
  });
}
