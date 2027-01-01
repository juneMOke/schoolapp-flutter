import 'dart:async';

// Livré avec flutter_test (dépendance transitive), pas déclaré au pubspec.
// ignore: depend_on_referenced_packages
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_cubit.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/cubit/dossier_state.dart';
import 'package:dartz/dartz.dart';

import 'dossier_fixtures.dart';

void main() {
  test(
    'ouvre le dossier, puis le relit une fois par rafale de changements',
    () {
      fakeAsync((async) {
        final repo = FakeDossierRepository(benoit());
        final cubit = DossierCubit(repo);
        unawaited(cubit.open('e1'));
        async.flushMicrotasks();
        expect(cubit.state.phase, DossierPhase.loaded);
        repo.result = Right(benedicte());
        for (var i = 0; i < 5; i++) {
          repo.poke();
        }
        async.flushMicrotasks();
        expect(repo.loads, 1);
        async.elapse(const Duration(milliseconds: 200));
        expect(repo.loads, 2);
        expect(cubit.state.view!.detail.student.firstName, 'Bénédicte');
        unawaited(cubit.close());
        async.flushMicrotasks();
      });
    },
  );

  test('fantômes seulement au-delà de 150 ms (Q4)', () {
    fakeAsync((async) {
      final repo = FakeDossierRepository(benoit())..gate = Completer<void>();
      final cubit = DossierCubit(repo);
      unawaited(cubit.open('e1'));
      async.elapse(const Duration(milliseconds: 100));
      expect(cubit.state.phase, DossierPhase.loading);
      expect(cubit.state.skeleton, isFalse);
      async.elapse(const Duration(milliseconds: 100));
      expect(cubit.state.skeleton, isTrue);
      repo.gate!.complete();
      async.flushMicrotasks();
      expect(cubit.state.phase, DossierPhase.loaded);
      unawaited(cubit.close());
      async.flushMicrotasks();
    });
  });

  test(
    'un échec d’ouverture donne l’erreur ; d’une relecture, garde la vue',
    () async {
      final repo = FakeDossierRepository.failing(const NetworkFailure());
      final cubit = DossierCubit(repo);
      await cubit.open('e1');
      expect(cubit.state.phase, DossierPhase.error);
      expect(cubit.state.failure, isA<NetworkFailure>());

      repo.result = Right(benoit());
      await cubit.reload();
      expect(cubit.state.phase, DossierPhase.loaded);

      repo.result = const Left(NetworkFailure());
      await cubit.reload();
      expect(cubit.state.phase, DossierPhase.loaded);
      expect(cubit.state.view, isNotNull);
      await cubit.close();
      await repo.dispose();
    },
  );
}
