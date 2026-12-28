import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';

import 'distribution_fixtures.dart';

void main() {
  late FakeBoardRepository board;
  late FakeMovementRepository movements;
  late ClassDistributionCubit cubit;
  const author = (name: 'Auteur Test', role: 'SECRETARY');

  setUp(() {
    board = FakeBoardRepository(schoolBoard);
    movements = FakeMovementRepository();
    cubit = ClassDistributionCubit(
      board: board,
      movements: movements,
      verdicts: movements.verdicts.stream,
    );
  });
  tearDown(() => cubit.close());

  Future<void> preview() =>
      cubit.preview(() => toDistribute, wait: Duration.zero);

  Future<bool> transfer({String student = 'p1a-f000', String to = 'p1b'}) =>
      cubit.move(
        yearId: 'y',
        levelId: 'p1',
        studentId: student,
        from: 'p1a',
        to: to,
        author: author,
      );

  test('RE2 : l’aperçu n’écrit rien, l’abandon non plus', () async {
    await preview();
    expect(cubit.state.plan!.lines, hasLength(44));
    cubit.closePlan();
    expect(cubit.state.plan, isNull);
    expect(movements.recorded, isEmpty);
  });

  test('RE3 : ce que l’aperçu montre est ce qui s’enregistre', () async {
    await preview();
    final shown = cubit.state.plan!.lines;
    expect(await cubit.applyPlan(yearId: 'y', author: author), isTrue);
    expect(movements.recorded.single.lines, shown);
    expect(movements.recorded.single.kind, MovementKind.distribution);
    expect(movements.recorded.single.author, author);
    expect(cubit.state.plan, isNull);
    final done = cubit.state.notice! as GestureDone;
    expect((done.count, done.classCount), (44, 2));
  });

  test('un aperçu périmé ne s’applique pas : il est refait et dit', () async {
    await preview();
    final before = cubit.state.plan;
    board.board = boardOf([
      level(
        'm3',
        '3ème maternelle',
        cycle: 'Maternelle',
        classes: toDistribute.classes,
        unplaced: toDistribute.unplaced.skip(1).toList(),
      ),
    ]);
    expect(await cubit.applyPlan(yearId: 'y', author: author), isFalse);
    expect(movements.recorded, isEmpty);
    expect(cubit.state.plan, isNot(before));
    expect(cubit.state.plan!.lines, hasLength(43));
    expect(cubit.state.planChanged, isTrue);
    expect(cubit.state.notice, const PlanChanged());
    // Le second appui porte sur ce qui est maintenant à l'écran.
    expect(await cubit.applyPlan(yearId: 'y', author: author), isTrue);
    expect(movements.recorded.single.lines, hasLength(43));
  });

  test('la lecture change sous un rééquilibrage ouvert : il suit', () async {
    cubit.openRebalance(uneven);
    cubit.follow(uneven);
    expect(cubit.state.planChanged, isFalse);
    cubit.follow(null);
    expect(cubit.state.plan, isNull);
    expect(cubit.state.notice, const PlanChanged(closed: true));
  });

  test('fermer pendant la relecture n’enregistre rien', () async {
    await preview();
    board.gate = Completer();
    final applying = cubit.applyPlan(yearId: 'y', author: author);
    cubit.closePlan();
    board.gate!.complete();
    expect(await applying, isFalse);
    expect(movements.recorded, isEmpty);
  });

  test('un double appui n’envoie qu’un geste', () async {
    movements.gate = Completer();
    final first = transfer();
    final second = transfer();
    expect(await second, isFalse);
    movements.gate!.complete();
    expect(await first, isTrue);
    expect(movements.recorded, hasLength(1));
    expect(cubit.state.isBusy, isFalse);
  });

  test('un transfert part avec sa classe d’origine', () async {
    await transfer();
    expect(movements.recorded.single.kind, MovementKind.transfer);
    expect(movements.recorded.single.lines, const [
      MovementLine(studentId: 'p1a-f000', from: 'p1a', to: 'p1b'),
    ]);
    expect(cubit.state.moved, {'p1a-f000'});
  });

  test('un élève parti entre-temps ne se transfère pas', () async {
    expect(await transfer(student: 'p1b-f000'), isFalse);
    expect(cubit.state.notice, const StudentMovedAway());
    expect(movements.recorded, isEmpty);
  });

  test('un élève désactivé ne se transfère pas', () async {
    board.board = boardOf([
      level(
        'p1',
        'P1',
        classes: [
          classroom('p1a', 'P1 A', [
            student(1, ClassGender.male, suspended: true),
          ]),
          classroom('p1b', 'P1 B'),
        ],
      ),
    ]);
    expect(await transfer(student: 's001'), isFalse);
    expect(cubit.state.notice, const StudentSuspended());
  });

  test('RE8 : placer un élève, puis les autres d’un coup', () async {
    await cubit.move(
      yearId: 'y',
      levelId: 'p3',
      studentId: 'p3-f000',
      from: null,
      to: 'p3b',
      author: author,
    );
    expect(movements.recorded.last.kind, MovementKind.placement);
    await cubit.placeAll(yearId: 'y', levelId: 'p3', author: author);
    expect(movements.recorded.last.kind, MovementKind.autoPlacement);
    expect(movements.recorded.last.lines, hasLength(3));
  });

  test('chaque refus arrive avec sa raison', () async {
    for (final refusal in MovementRefusal.values) {
      movements.failure = MovementRefusedFailure(refusal);
      await cubit.undo('m', author: author);
      expect(cubit.state.notice, GestureRefused(refusal));
    }
    movements.failure = const StorageFailure('x');
    await transfer();
    expect(cubit.state.notice, isA<GestureFailed>());
  });

  test('annuler attend le geste en cours au lieu de se perdre', () async {
    movements.gate = Completer();
    final first = transfer();
    final undo = cubit.undo('m0', author: author);
    await pumpEventQueue();
    expect(movements.undone, isEmpty);
    movements.gate!.complete();
    await first;
    await undo;
    expect(movements.undone, ['m0']);
    expect(cubit.state.notice, const GestureUndone(restored: 1, kept: 0));
  });

  test(
    'RE19, RE20 : le verdict du serveur se dit, deux fois s’il faut',
    () async {
      const verdict = MovementVerdict(
        movementId: 'm',
        schoolLevelId: 'm3',
        skipped: 2,
      );
      movements.verdicts.add(verdict);
      await pumpEventQueue();
      final first = cubit.state.noticeId;
      expect(
        cubit.state.notice,
        const ServerVerdicts([ServerVerdict(levelId: 'm3', skipped: 2)]),
      );
      movements.verdicts.add(verdict);
      await pumpEventQueue();
      expect(cubit.state.noticeId, first + 1);
      expect(
        cubit.state.notice,
        const ServerVerdicts([ServerVerdict(levelId: 'm3', skipped: 4)]),
      );
    },
  );

  test('RE31 : une inscription refusée se dit à part', () async {
    movements.verdicts.add(
      const MovementVerdict(
        movementId: 'm',
        schoolLevelId: 'm3',
        enrollmentRefused: 1,
      ),
    );
    await pumpEventQueue();
    expect(
      cubit.state.notice,
      const ServerVerdicts([
        ServerVerdict(levelId: 'm3', enrollmentRefused: 1),
      ]),
    );
  });
}
