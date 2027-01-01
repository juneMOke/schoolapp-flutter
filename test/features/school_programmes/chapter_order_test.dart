import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/school_programmes/domain/services/chapter_order.dart';

import 'programmes_fixture.dart';

void main() {
  final order = ChapterOrder.of(opDetail);
  List<String> ids(ChapterOrder o) => [for (final s in o.slots) s.chapterId];

  test('sans geste, rien n\'est changé', () {
    expect(order.dirty, isFalse);
    expect(order.moves, isEmpty);
  });

  test('un chapitre commencé ne bouge pas', () {
    for (final id in ['c1', 'c2', 'c3']) {
      expect(order.step(id, down: true), isNull, reason: id);
      expect(order.step(id, down: false), isNull, reason: id);
      expect(order.place(id, 'p3', 0), isNull, reason: id);
    }
  });

  test('aucun chapitre ne passe devant un chapitre commencé', () {
    expect(order.step('c4', down: false), isNull);
    expect(order.place('c5', 'p2', 0), isNull);
    expect(order.place('c5', 'p2', 1), isNotNull);
  });

  test('une période clôturée ne reçoit rien', () {
    expect(order.place('c4', 'p1', 2), isNull);
  });

  test('au bord d\'une période, il change de période sans changer de rang', () {
    final next = order.step('c4', down: true)!;
    expect(ids(next), ids(order));
    expect(next.slots[3].periodId, 'p3');
    expect(next.dirty, isTrue);
    final move = next.moves.single;
    expect((move.from, move.to), (4, 4));
    expect((move.fromPeriodId, move.toPeriodId), ('p2', 'p3'));
  });

  test('dans sa période, il échange avec son voisin et lui seul est cité', () {
    final next = order.step('c6', down: false)!;
    expect(ids(next), ['c1', 'c2', 'c3', 'c4', 'c6', 'c5']);
    expect(next.moves.single.chapter.id, 'c6');
    expect((next.moves.single.from, next.moves.single.to), (6, 5));
  });

  test('revenu à sa place, plus rien n\'est changé', () {
    final back = order.step('c6', down: false)!.step('c6', down: true)!;
    expect(back.dirty, isFalse);
    expect(back.moves, isEmpty);
  });

  test('le dernier chapitre ne descend pas plus bas', () {
    expect(order.step('c6', down: true), isNull);
  });

  test('un chapitre sans période peut en rejoindre une', () {
    final loose = ChapterOrder.of(
      SchoolProgrammesWire.detail(
        detailJson(
          chapters: [
            chapterJson('c1', 1, 'Un', 'p2'),
            chapterJson('c2', 2, 'Deux', null),
          ],
        ),
      ),
    );
    expect(loose.slots.last.periodId, isNull);
    expect(loose.step('c2', down: false)!.slots.last.periodId, 'p3');
    expect(loose.step('c1', down: true)!.slots.first.periodId, 'p3');
    expect(loose.place('c1', null, 0), isNull);
  });

  test(
    'commencé sans période, il ne retient pas ceux qui en reçoivent une',
    () {
      final v1 = ChapterOrder.of(
        SchoolProgrammesWire.detail(
          detailJson(
            chapters: [
              chapterJson('c1', 1, 'Un', null, started: ['a']),
              chapterJson('c2', 2, 'Deux', null),
              chapterJson('c3', 3, 'Trois', null),
            ],
          ),
        ),
      );
      final up = v1.step('c2', down: false)!;
      expect(up.slots.first, (chapterId: 'c2', periodId: 'p3'));
      expect(v1.place('c3', 'p2', 0), isNotNull);
      // Mais il garde sa place parmi ceux qui n'en ont pas.
      expect(v1.place('c3', null, 0), isNull);
      expect(v1.step('c1', down: false), isNull);
      expect(v1.programme.chapter('c1')!.settled, isFalse);
    },
  );
}
