import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_cubit.dart';

import 'suivi_fixture.dart';

void main() {
  late StreamController<Set<String>> pulls;
  late Either<Failure, List<CourseTracking>> local;
  var reads = 0;

  setUp(() {
    pulls = StreamController.broadcast();
    local = Right(suiviCourses);
    reads = 0;
  });
  tearDown(() => pulls.close());

  EvaluationsCubit build() {
    final cubit = EvaluationsCubit(
      read: () async {
        reads++;
        return local;
      },
      pull: () async => null,
      schoolToday: () => suiviToday,
      mainResource: 'cours',
      pulls: pulls.stream,
      watched: const {'notes'},
    );
    addTearDown(cubit.close);
    return cubit;
  }

  test('à faire et à venir, triés par date', () async {
    final cubit = build();
    await cubit.load();
    expect(cubit.state.status, EvaluationsStatus.ready);
    expect([for (final e in cubit.state.todo) e.eval.id], ['e2', 'e3']);
    expect([for (final e in cubit.state.coming) e.eval.id], ['e4', 'e5']);
  });

  test('une tablette vide attend la fin du tirage', () async {
    local = const Right([]);
    final cubit = build();
    final seen = <EvaluationsStatus>[];
    final sub = cubit.stream.listen((s) => seen.add(s.status));
    await cubit.load();
    await Future<void>.delayed(Duration.zero);
    expect(seen, [EvaluationsStatus.ready]);
    expect(cubit.state.courses, isEmpty);
    await sub.cancel();
  });

  test('une lecture ratée après coup garde ce qui est affiché', () async {
    final cubit = build();
    await cubit.load();
    local = const Left(StorageFailure('x'));
    await cubit.refresh();
    expect(cubit.state.status, EvaluationsStatus.ready);
    expect(cubit.state.courses, suiviCourses);
  });

  test('seule une descente qui le concerne le relit', () async {
    final cubit = build();
    await cubit.load();
    final before = reads;
    pulls.add({'factures'});
    await Future<void>.delayed(Duration.zero);
    expect(reads, before);
    pulls.add({'notes'});
    await Future<void>.delayed(Duration.zero);
    expect(reads, before + 1);
  });

  test("l'adresse rouvre une évaluation, la fermer rend son cours", () async {
    final cubit = build();
    await cubit.load();
    cubit.follow(
      list: EvaluationsList.courses,
      courseId: 'k7a',
      evaluationId: 'e3',
    );
    expect(cubit.state.evaluation?.eval.id, 'e3');
    cubit.closeEvaluation();
    expect(cubit.state.evaluation, isNull);
    expect(cubit.state.course?.coursId, 'k7a');
    expect(cubit.state.period?.id, 'p4');
  });

  test('sans période demandée, celle en cours', () async {
    final cubit = build();
    await cubit.load();
    cubit.openCourse('k7a');
    expect(cubit.state.period?.id, 'p4');
    cubit.openCourse('k7a', periodId: 'sem2', exam: true);
    expect(cubit.state.period?.isExam, isTrue);
  });
}
