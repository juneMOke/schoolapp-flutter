import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement_repository.dart';

const _families = [
  'AMBA', 'BOLA', 'DIBWE', 'EKILA', 'FUNDI', 'ILUNGA', 'KALALA', 'LOBO', //
  'MASIKA', 'NGOY', 'OKITO', 'PEMBA', 'SALUMU', 'TSHALA', 'WANGA',
];
const _others = ['MBOMBO', 'NSIMBA', 'LUKUSA', 'KIALA', 'MPUTU', 'NZUZI'];
const _girls = ['Grâce', 'Divine', 'Naomie', 'Ruth', 'Esther', 'Plamedi'];
const _boys = ['Josué', 'Daniel', 'Exaucé', 'Samuel', 'Trésor', 'Jonathan'];

/// Un élève inventé ; le même [n] redonne le même.
BoardStudent student(
  int n,
  ClassGender gender, {
  String prefix = 's',
  StudentPlacement? placement,
  bool suspended = false,
  bool pending = false,
}) => BoardStudent(
  id: '$prefix${n.toString().padLeft(3, '0')}',
  enrollmentId: 'e-$prefix$n',
  lastName: _families[n % _families.length],
  surname: _others[(n ~/ 2) % _others.length],
  firstName: (gender == ClassGender.female ? _girls : _boys)[n % 6],
  gender: gender,
  placement: placement,
  isPending: pending,
  suspension: suspended ? BoardSuspension(since: DateTime(2026, 12)) : null,
);

List<BoardStudent> roster(
  String prefix, {
  required int girls,
  required int boys,
  int others = 0,
  StudentPlacement? placement,
}) => [
  for (var i = 0; i < girls; i++)
    student(i, ClassGender.female, prefix: '$prefix-f', placement: placement),
  for (var i = 0; i < boys; i++)
    student(i, ClassGender.male, prefix: '$prefix-m', placement: placement),
  for (var i = 0; i < others; i++)
    student(i, ClassGender.other, prefix: '$prefix-o', placement: placement),
];

BoardLevel level(
  String id,
  String name, {
  List<BoardClass> classes = const [],
  List<BoardStudent> unplaced = const [],
  String cycle = 'Primaire',
  String? code,
}) => BoardLevel(
  id: id,
  name: name,
  catalogCode: code,
  cycleId: cycle,
  cycleName: cycle,
  classes: classes,
  unplaced: unplaced,
);

BoardClass classroom(String id, String name, [List<BoardStudent>? students]) =>
    BoardClass(id: id, name: name, students: students ?? const []);

/// L'école des maquettes : un niveau de chaque situation.
final toDistribute = level(
  'm3',
  '3ème maternelle',
  cycle: 'Maternelle',
  classes: [
    classroom('m3a', '3ème maternelle A'),
    classroom('m3b', '3ème maternelle B'),
  ],
  unplaced: roster('m3', girls: 23, boys: 21),
);

final balanced = level(
  'p1',
  '1ère primaire',
  classes: [
    classroom('p1a', '1ère primaire A', roster('p1a', girls: 13, boys: 13)),
    classroom('p1b', '1ère primaire B', roster('p1b', girls: 13, boys: 13)),
  ],
);

final newcomers = level(
  'p3',
  '3ème primaire',
  classes: [
    classroom('p3a', '3ème primaire A', roster('p3a', girls: 11, boys: 12)),
    classroom('p3b', '3ème primaire B', roster('p3b', girls: 10, boys: 12)),
  ],
  unplaced: roster('p3', girls: 2, boys: 1),
);

final uneven = level(
  'h1',
  '1ère humanités Scientifique',
  cycle: 'Humanités',
  classes: [
    classroom(
      'h1a',
      '1ère humanités Scientifique A',
      roster('h1a', girls: 10, boys: 3),
    ),
    classroom(
      'h1b',
      '1ère humanités Scientifique B',
      roster('h1b', girls: 3, boys: 10),
    ),
  ],
);

final single = level(
  'p2',
  '2ème primaire',
  classes: [
    classroom('p2a', '2ème primaire A', roster('p2a', girls: 14, boys: 12)),
  ],
);

ClassesBoard boardOf(List<BoardLevel> levels) => ClassesBoard(
  academicYearId: 'y',
  cycles: [
    for (final (family, name) in [
      (CycleFamily.maternelle, 'Maternelle'),
      (CycleFamily.primaire, 'Primaire'),
      (CycleFamily.cteb, 'CTEB'),
      (CycleFamily.humanites, 'Humanités'),
    ])
      if (levels.where((l) => l.cycleName == name).toList() case final kept
          when kept.isNotEmpty)
        BoardCycle(family: family, name: name, levels: kept),
  ],
);

final schoolBoard = boardOf([
  toDistribute,
  balanced,
  single,
  newcomers,
  uneven,
]);

/// La lecture, en mémoire.
class FakeBoardRepository implements ClassesBoardRepository {
  FakeBoardRepository(this.board);

  ClassesBoard board;
  Failure? failure;
  Completer<void>? gate;

  /// Les classes de l'enseignant connecté.
  Set<String> own = const {};
  final announce = StreamController<void>.broadcast();

  void change(ClassesBoard next) {
    board = next;
    announce.add(null);
  }

  @override
  Stream<void> get changes => announce.stream;

  @override
  Future<Either<Failure, ClassesBoard>> read(String academicYearId) async {
    await gate?.future;
    return failure == null ? Right(board) : Left(failure!);
  }

  @override
  Future<Either<Failure, Set<String>>> ownClassroomIds() async => Right(own);

  @override
  Future<Either<Failure, PastYearBoard>> rereadPast(String id) => readPast(id);

  @override
  Future<Either<Failure, PastYearBoard>> readPast(String id) async =>
      throw UnimplementedError();
}

typedef Recorded = ({
  String levelId,
  MovementKind kind,
  List<MovementLine> lines,
  MovementAuthor author,
});

/// Les gestes, en mémoire ; [onRecord] peut changer la lecture.
class FakeMovementRepository implements ClassroomMovementRepository {
  final recorded = <Recorded>[];
  final undone = <String>[];
  Failure? failure;
  Completer<void>? gate;
  List<ClassroomMovement> movements = [];
  MovementUndone undoResult = const MovementUndone(restored: 1, kept: 0);
  void Function(Recorded)? onRecord;
  final announce = StreamController<Set<String>>.broadcast();
  final verdicts = StreamController<MovementVerdict>.broadcast();

  @override
  Stream<Set<String>> get changes => announce.stream;

  @override
  Future<Either<Failure, String>> record({
    required String academicYearId,
    required String schoolLevelId,
    required MovementKind kind,
    required List<MovementLine> lines,
    required MovementAuthor author,
  }) async {
    await gate?.future;
    if (failure case final error?) return Left(error);
    final entry = (
      levelId: schoolLevelId,
      kind: kind,
      lines: lines,
      author: author,
    );
    recorded.add(entry);
    onRecord?.call(entry);
    return Right('mv${recorded.length}');
  }

  @override
  Future<Either<Failure, MovementUndone>> undo(
    String movementId, {
    required MovementAuthor author,
  }) async {
    if (failure case final error?) return Left(error);
    undone.add(movementId);
    return Right(undoResult);
  }

  @override
  Future<Either<Failure, List<ClassroomMovement>>> history({
    required String academicYearId,
    required String schoolLevelId,
  }) async => Right(movements);
}

/// [board] après [lines] : chaque élève quitte sa place pour la nouvelle.
ClassesBoard moveLines(ClassesBoard board, List<MovementLine> lines) {
  final to = {for (final l in lines) l.studentId: l.to};
  BoardLevel moved(BoardLevel level) {
    final everyone = [
      ...level.unplaced,
      ...level.classes.expand((c) => c.students),
    ];
    return BoardLevel(
      id: level.id,
      name: level.name,
      catalogCode: level.catalogCode,
      cycleId: level.cycleId,
      cycleName: level.cycleName,
      unplaced: [
        for (final s in level.unplaced)
          if (!to.containsKey(s.id)) s,
      ],
      classes: [
        for (final c in level.classes)
          BoardClass(
            id: c.id,
            name: c.name,
            students: [
              for (final s in everyone)
                if (to.containsKey(s.id)
                    ? to[s.id] == c.id
                    : c.students.contains(s))
                  s,
            ],
          ),
      ],
    );
  }

  return ClassesBoard(
    academicYearId: board.academicYearId,
    cycles: [
      for (final cycle in board.cycles)
        BoardCycle(
          family: cycle.family,
          name: cycle.name,
          levels: cycle.levels.map(moved).toList(),
        ),
    ],
  );
}

/// L'école de la maquette : 4 niveaux à traiter, 1 réparti, 16 à classe
/// unique.
final mockupBoard = boardOf([
  toDistribute,
  for (var i = 1; i < 3; i++) _single('m$i', '$iᵉ maternelle', 'Maternelle'),
  balanced,
  single,
  newcomers,
  for (var i = 4; i < 7; i++) _single('p$i', '$ième primaire', 'Primaire'),
  level(
    'c7',
    '7ème (CTEB)',
    cycle: 'CTEB',
    classes: [
      for (final l in 'ABC'.split('')) classroom('c7$l', '7ème CTEB $l'),
    ],
    unplaced: roster('c7', girls: 38, boys: 30),
  ),
  _single('c8', '8ème (CTEB)', 'CTEB'),
  uneven,
  for (var i = 2; i < 11; i++) _single('h$i', '$iᵉ humanités', 'Humanités'),
]);

BoardLevel _single(String id, String name, String cycle) => level(
  id,
  name,
  cycle: cycle,
  classes: [classroom('${id}a', name, roster(id, girls: 12, boys: 11))],
);
