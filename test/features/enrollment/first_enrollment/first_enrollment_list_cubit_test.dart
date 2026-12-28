import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/repositories/first_enrollment_repository.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/usecases/load_first_enrollment_use_case.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';

class _MockLoad extends Mock implements LoadFirstEnrollmentUseCase {}

void main() {
  late _MockLoad load;
  late FirstEnrollmentListCubit cubit;

  FirstEnrollmentRow row(String id, {bool draft = false}) => FirstEnrollmentRow(
    enrollmentId: id,
    studentId: 's$id',
    enrollmentType: 'NEW_ENROLLMENT',
    lastName: 'MBALA',
    surname: '',
    firstName: 'ERIC',
    isFemale: false,
    enrollmentDate: '2026-09-05',
    isDraft: draft,
  );

  setUp(() {
    load = _MockLoad();
    cubit = FirstEnrollmentListCubit(
      load,
      schoolToday: () => DateTime(2026, 9, 5),
    );
  });
  tearDown(() => cubit.close());

  test('charge l’année puis projette la requête courante', () async {
    when(() => load('ay')).thenAnswer(
      (_) async => Right(
        FirstEnrollmentSnapshot(rows: [row('1'), row('2', draft: true)]),
      ),
    );

    cubit.apply(const FirstEnrollmentQuery(list: FirstEnrollmentList.drafts));
    await cubit.load('ay');

    expect(cubit.state.status, FirstEnrollmentLoadStatus.ready);
    expect(cubit.state.view!.matchCount, 1);
    expect(cubit.state.view!.counts.of(FirstEnrollmentList.all), 2);
  });

  test('une requête se projette sans relire la base', () async {
    when(() => load('ay')).thenAnswer(
      (_) async => Right(
        FirstEnrollmentSnapshot(rows: [row('1'), row('2', draft: true)]),
      ),
    );
    await cubit.load('ay');

    cubit.apply(const FirstEnrollmentQuery(list: FirstEnrollmentList.complete));

    expect(cubit.state.view!.pageRows.single.enrollmentId, '1');
    verify(() => load('ay')).called(1);
  });

  test(
    'une relecture garde les lignes affichées pendant le chargement',
    () async {
      when(() => load('ay')).thenAnswer(
        (_) async => Right(FirstEnrollmentSnapshot(rows: [row('1')])),
      );
      await cubit.load('ay');

      final states = <FirstEnrollmentListState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.refresh();
      await sub.cancel();

      expect(states.first.status, FirstEnrollmentLoadStatus.loading);
      expect(states.first.isFirstLoad, isFalse);
      expect(states.first.view, isNotNull);
    },
  );

  test('une lecture en échec passe en erreur', () async {
    when(
      () => load('ay'),
    ).thenAnswer((_) async => const Left(StorageFailure('boom')));

    await cubit.load('ay');

    expect(cubit.state.status, FirstEnrollmentLoadStatus.failure);
  });

  group('à l’arrivée d’un flux', () {
    late StreamController<Set<String>> pulls;
    late FirstEnrollmentListCubit live;
    late List<FirstEnrollmentRow> rows;

    setUp(() async {
      pulls = StreamController<Set<String>>.broadcast();
      rows = const [];
      when(
        () => load('ay'),
      ).thenAnswer((_) async => Right(FirstEnrollmentSnapshot(rows: rows)));
      live = FirstEnrollmentListCubit(
        load,
        schoolToday: () => DateTime(2026, 9, 5),
        pulls: pulls.stream,
      );
      await live.load('ay');
    });
    tearDown(() async {
      if (!live.isClosed) await live.close();
      await pulls.close();
    });

    test('la liste se remplit sans attendre la fin de la copie', () async {
      expect(live.state.view!.matchCount, 0);

      rows = [row('1'), row('2')];
      pulls.add({'enrollment_snapshots'});
      await pumpEventQueue();

      expect(live.state.view!.matchCount, 2);
    });

    test('un flux que la liste ne lit pas ne la relit pas', () async {
      pulls.add({'boutique_sales'});
      await pumpEventQueue();

      verify(() => load('ay')).called(1);
    });

    test('fermée, la liste n’écoute plus', () async {
      await live.close();

      expect(pulls.hasListener, isFalse);
    });
  });
}
