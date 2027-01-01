import 'package:dartz/dartz.dart';
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_failures.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';

import 'documents_demo.dart';
import 'documents_harness.dart';

void main() {
  late FakeDocumentsRepository repository;
  late DocumentGenerationCubit cubit;
  const choice = ResultDocumentChoice(cibleKey: t2);
  final running = demoDocument(50, status: 'EN_COURS', value: null, done: 6);

  setUp(() {
    repository = FakeDocumentsRepository();
    cubit = DocumentGenerationCubit(repository, CountingIds());
  });
  tearDown(() => cubit.close());

  test('suit la tâche jusqu’à sa fin', () {
    fakeAsync((async) {
      repository.tracking = [Right(running), Right(demoDocument(50))];
      cubit.generate('y1', choice);
      async.flushMicrotasks();
      expect(cubit.state.status, DocumentGenerationStatus.running);
      async.elapse(const Duration(seconds: 3));
      expect(cubit.state.document!.classesDone, 6);
      async.elapse(const Duration(seconds: 3));
      expect(cubit.state.status, DocumentGenerationStatus.done);
      final polls = repository.followed.length;
      async.elapse(const Duration(minutes: 1));
      expect(repository.followed, hasLength(polls));
    });
  });

  test('après une coupure, la même demande garde son identifiant', () async {
    repository.generation = [
      const Left(NetworkFailure('x')),
      const Left(NetworkFailure('x')),
      Right(demoDocument(1)),
    ];
    await cubit.generate('y1', choice);
    await cubit.generate('y1', choice);
    expect(repository.generated.map((g) => g.$2), ['id-1', 'id-1']);
    await cubit.generate(
      'y1',
      choice.copyWith(order: ResultDocumentOrder.alphabetical),
    );
    expect(repository.generated.last.$2, 'id-2');
  });

  test('un refus net rend un nouvel identifiant', () async {
    repository.generation = [
      const Left(
        ApiValidationFailure(
          code: ApiErrorCode.validation,
          detailCode: 'NO_STUDENT',
        ),
      ),
      Right(demoDocument(1)),
    ];
    await cubit.generate('y1', choice);
    expect(cubit.state.status, DocumentGenerationStatus.failure);
    await cubit.generate('y1', choice);
    expect(repository.generated.map((g) => g.$2), ['id-1', 'id-2']);
  });

  test('une autre génération : on la suit, en disant que la nôtre attend', () {
    fakeAsync((async) {
      repository
        ..generation = [const Left(ResultDocumentRunningFailure('autre'))]
        ..tracking = [Right(running), Right(demoDocument(50))];
      cubit.generate('y1', choice);
      async.flushMicrotasks();
      expect(repository.followed, ['autre']);
      expect(cubit.state.blocked, isTrue);
      expect(cubit.state.busy, isTrue);
      async.elapse(const Duration(seconds: 3));
      expect(cubit.state.busy, isFalse);
      expect(cubit.state.blocked, isTrue);
    });
  });

  test('un définitif déjà fait est retrouvé, pas refait', () async {
    repository
      ..generation = [
        Left(
          ApiValidationFailure(
            code: ApiErrorCode.validation,
            detailCode: 'DOCUMENT_ALREADY_FINAL',
            details: {'id': uid(950)},
          ),
        ),
      ]
      ..tracking = [Right(demoDocument(50, value: 'DEFINITIF'))];
    await cubit.generate('y1', choice);
    expect(repository.followed, [uid(950)]);
    expect(cubit.state.already, isTrue);
    expect(cubit.state.status, DocumentGenerationStatus.done);
  });

  test('un suivi sans réponse ne dit pas « échec »', () {
    fakeAsync((async) {
      repository.tracking = [
        const Left(NetworkFailure('x')),
        Right(demoDocument(50)),
      ];
      cubit.generate('y1', choice);
      async.elapse(const Duration(seconds: 3));
      expect(cubit.state.lost, isTrue);
      expect(cubit.state.busy, isTrue);
      async.elapse(const Duration(seconds: 10));
      expect(cubit.state.status, DocumentGenerationStatus.done);
    });
  });
}
