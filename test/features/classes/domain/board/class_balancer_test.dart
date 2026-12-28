import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_balancer.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';

List<BalancedStudent> students(
  int girls,
  int boys, {
  int others = 0,
  String prefix = '',
  int handGirls = 0,
}) => [
  for (var i = 0; i < girls; i++)
    BalancedStudent(
      id: '${prefix}f$i',
      gender: ClassGender.female,
      placedByHand: i < handGirls,
    ),
  for (var i = 0; i < boys; i++)
    BalancedStudent(id: '${prefix}m$i', gender: ClassGender.male),
  for (var i = 0; i < others; i++)
    BalancedStudent(id: '${prefix}o$i', gender: ClassGender.other),
];

Map<String, ClassLoad> loadsAfter(
  Map<String, List<BalancedStudent>> rosters,
  List<ClassAssignment> moves,
) {
  final gender = {
    for (final s in rosters.values.expand((r) => r)) s.id: s.gender,
  };
  final loads = {
    for (final e in rosters.entries)
      e.key: ClassLoad.of(e.value.map((s) => s.gender)),
  };
  for (final m in moves) {
    loads[m.from!] = loads[m.from!]!.minus(gender[m.studentId]!);
    loads[m.to] = loads[m.to]!.plus(gender[m.studentId]!);
  }
  return loads;
}

Map<String, ClassLoad> placed(int classes, List<BalancedStudent> all) {
  final loads = {for (var i = 0; i < classes; i++) 'c$i': const ClassLoad()};
  final gender = {for (final s in all) s.id: s.gender};
  for (final a in ClassBalancer.place(loads, all)) {
    loads[a.to] = loads[a.to]!.plus(gender[a.studentId]!);
  }
  return loads;
}

void main() {
  group('répartir', () {
    test('3ème maternelle : 12/10 et 11/11, comme la maquette', () {
      expect(placed(2, students(23, 21)).values, const [
        ClassLoad(girls: 12, boys: 10),
        ClassLoad(girls: 11, boys: 11),
      ]);
    });

    test('7ème CTEB : 68 élèves dans 3 classes, écart de 1', () {
      final loads = placed(3, students(38, 30)).values;
      expect(loads.map((l) => l.total), [23, 23, 22]);
      expect(ClassLoad.gapOf(loads), 1);
    });

    test('un élève « autre » est placé et compte dans l’effectif seul', () {
      final loads = placed(2, students(2, 2, others: 1)).values;
      expect(loads.map((l) => l.total).reduce((a, b) => a + b), 5);
      expect(loads.map((l) => l.others).reduce((a, b) => a + b), 1);
    });

    test('aucune classe : rien à placer', () {
      expect(ClassBalancer.place(const {}, students(1, 1)), isEmpty);
    });
  });

  test('la classe recommandée exclut la classe actuelle', () {
    const loads = {
      'a': ClassLoad(girls: 1, boys: 9),
      'b': ClassLoad(girls: 4, boys: 4),
      'c': ClassLoad(girls: 4, boys: 2),
    };
    expect(ClassBalancer.recommend(loads, ClassGender.female), 'a');
    expect(
      ClassBalancer.recommend(loads, ClassGender.female, except: 'a'),
      'c',
      reason: 'autant de filles en b et c : la moins chargée',
    );
    expect(
      ClassBalancer.recommend(
        const {'a': ClassLoad()},
        ClassGender.male,
        except: 'a',
      ),
      isNull,
    );
  });

  group('rééquilibrer', () {
    test('1ère humanités : écart de 7, 6 transferts suffisent', () {
      final rosters = {
        'a': students(10, 3, prefix: 'a'),
        'b': students(3, 10, prefix: 'b'),
      };
      expect(
        ClassLoad.gapOf(const [
          ClassLoad(girls: 10, boys: 3),
          ClassLoad(girls: 3, boys: 10),
        ]),
        7,
      );
      final moves = ClassBalancer.rebalance(rosters);
      expect(moves, hasLength(6));
      expect(ClassLoad.gapOf(loadsAfter(rosters, moves).values), 1);
    });

    test('les élèves placés à la main restent si un autre peut partir', () {
      final rosters = {
        'a': students(10, 3, prefix: 'a', handGirls: 3),
        'b': students(3, 10, prefix: 'b'),
      };
      final moved = ClassBalancer.rebalance(rosters).map((m) => m.studentId);
      expect(moved.toSet().intersection({'af0', 'af1', 'af2'}), isEmpty);
    });

    test('ils partent en dernier recours', () {
      final rosters = {
        'a': students(6, 0, prefix: 'a', handGirls: 5),
        'b': students(0, 0),
      };
      final moves = ClassBalancer.rebalance(rosters);
      expect(moves, hasLength(3));
      expect(moves.first.studentId, 'af5');
    });

    test('à nombre égal, la cible épargne les placés à la main', () {
      // 3 filles pour 2 classes : la classe qui garde la fille de plus est
      // celle dont toutes les filles ont été placées à la main.
      final rosters = {
        'a': [...students(0, 4, prefix: 'a'), ...students(0, 0)],
        'b': students(3, 0, prefix: 'b', handGirls: 3),
      };
      final moves = ClassBalancer.rebalance(rosters);
      expect(ClassLoad.gapOf(loadsAfter(rosters, moves).values), lessThan(2));
    });

    test('les « autres » ne comptent que dans l’effectif', () {
      final rosters = {
        'a': students(4, 5, others: 3, prefix: 'a'),
        'b': students(7, 6, prefix: 'b'),
      };
      final moves = ClassBalancer.rebalance(rosters);
      expect(moves, hasLength(1));
      expect(ClassLoad.gapOf(loadsAfter(rosters, moves).values), lessThan(2));
    });

    test('déjà au mieux : aucun transfert', () {
      expect(
        ClassBalancer.rebalance({
          'a': students(14, 12, prefix: 'a'),
          'b': students(13, 13, prefix: 'b'),
        }),
        isEmpty,
      );
    });

    test('tout niveau revient à un écart de 1, sans perdre personne', () {
      final random = Random(7);
      for (var run = 0; run < 400; run++) {
        final rosters = {
          for (var c = 0; c < 2 + random.nextInt(6); c++)
            'c$c': students(
              random.nextInt(20),
              random.nextInt(20),
              others: random.nextInt(3),
              prefix: 'c$c-',
            ),
        };
        final moves = ClassBalancer.rebalance(rosters);
        final after = loadsAfter(rosters, moves);
        expect(ClassLoad.gapOf(after.values), lessThan(2));
        expect(moves.map((m) => m.studentId).toSet(), hasLength(moves.length));
        expect(moves.every((m) => m.from != m.to), isTrue);
      }
    });
  });
}
