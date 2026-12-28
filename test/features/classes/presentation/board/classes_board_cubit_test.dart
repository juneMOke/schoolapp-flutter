import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board_repository.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';

class _Repository implements ClassesBoardRepository {
  final announce = StreamController<void>.broadcast();
  final reads = <String>[];
  Completer<void>? gate;
  Failure? failure;

  @override
  Stream<void> get changes => announce.stream;

  @override
  Future<Either<Failure, ClassesBoard>> read(String id) async {
    reads.add(id);
    await gate?.future;
    final error = failure;
    return error == null
        ? Right(ClassesBoard(academicYearId: id, cycles: const []))
        : Left(error);
  }

  @override
  Future<Either<Failure, Set<String>>> ownClassroomIds() async =>
      const Right({});

  @override
  Future<Either<Failure, PastYearBoard>> rereadPast(String id) async {
    reads.add('kept:$id');
    return Right(
      PastYearBoard(
        board: ClassesBoard(academicYearId: id, cycles: const []),
        fetchedAt: DateTime(2026, 12),
        isFresh: true,
      ),
    );
  }

  @override
  Future<Either<Failure, PastYearBoard>> readPast(String id) async {
    reads.add('past:$id');
    return Right(
      PastYearBoard(
        board: ClassesBoard(academicYearId: id, cycles: const []),
        fetchedAt: DateTime(2026, 12),
        isFresh: false,
      ),
    );
  }
}

void main() {
  late _Repository repository;
  late ClassesBoardCubit cubit;
  const current = ClassesBoardScope(academicYearId: 'y');

  setUp(() {
    repository = _Repository();
    cubit = ClassesBoardCubit(repository);
  });
  tearDown(() => cubit.close());

  test('un changement annoncé relit l’année courante', () async {
    await cubit.open(current);
    repository.announce.add(null);
    await pumpEventQueue();
    expect(repository.reads, ['y', 'y']);
    expect(cubit.state.status, ClassesBoardStatus.ready);
  });

  test('dix annonces pendant une lecture n’en demandent qu’une', () async {
    await cubit.open(current);
    repository.gate = Completer();
    for (var i = 0; i < 10; i++) {
      repository.announce.add(null);
    }
    await pumpEventQueue();
    repository.gate!.complete();
    await pumpEventQueue();
    expect(repository.reads, hasLength(3));
  });

  test('changer d’année pendant une lecture garde la dernière', () async {
    repository.gate = Completer();
    final first = cubit.open(current);
    await cubit.open(const ClassesBoardScope(academicYearId: 'z'));
    repository.gate!.complete();
    await first;
    expect(cubit.state.board!.academicYearId, 'z');
  });

  test('une relecture qui échoue laisse la page affichée', () async {
    await cubit.open(current);
    repository.failure = const StorageFailure('x');
    await cubit.refresh();
    expect(cubit.state.status, ClassesBoardStatus.ready);
  });

  test('une année passée hors ligne dit de quand elle date', () async {
    await cubit.open(
      const ClassesBoardScope(academicYearId: 'old', isCurrent: false),
    );
    expect(cubit.state.staleSince, DateTime(2026, 12));
    repository.announce.add(null);
    await pumpEventQueue();
    // Relue de la copie, pour les motifs arrivés après elle ; jamais retirée.
    expect(repository.reads, ['past:old', 'kept:old']);
    expect(cubit.state.staleSince, DateTime(2026, 12));
  });
}
