import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';

import '../school_programmes/programmes_fixture.dart';

class _Repository extends Mock implements TeacherCoursesRepository {}

class _Signals extends Mock implements ResourceSyncSignals {}

void main() {
  late _Repository repository;
  late _Signals signals;
  late void Function() signal;
  late bool watching;
  late TeacherCoursesCubit cubit;
  final data = TeacherCourses(
    courses: [
      TeacherCourse(programme: SchoolProgrammesWire.detail(detailJson())),
    ],
  );

  setUp(() {
    repository = _Repository();
    signals = _Signals();
    watching = false;
    when(signals.pull).thenAnswer((_) async {});
    when(() => signals.watch(any())).thenAnswer((call) {
      signal = call.positionalArguments.single as void Function();
      watching = true;
      return () => watching = false;
    });
    when(repository.load).thenAnswer((_) async => Right(data));
    cubit = TeacherCoursesCubit(
      repository: repository,
      source: signals,
      newId: () => 'x',
    );
  });

  test('un signal relit, et un échec garde ce qui est affiché', () async {
    await cubit.load();
    expect(cubit.state.data, data);
    when(
      repository.load,
    ).thenAnswer((_) async => const Left(StorageFailure('x')));
    signal();
    await pumpEventQueue();
    verify(repository.load).called(2);
    expect(cubit.state.load, TeacherCoursesLoad.ready);
    expect(cubit.state.data, data);
    await cubit.close();
    expect(watching, isFalse);
  });

  test('une première lecture en échec le dit, puis se reprend', () async {
    when(
      repository.load,
    ).thenAnswer((_) async => const Left(StorageFailure('x')));
    await cubit.load();
    expect(cubit.state.load, TeacherCoursesLoad.failure);
    when(repository.load).thenAnswer((_) async => Right(data));
    await cubit.refresh();
    verify(signals.pull).called(1);
    expect(cubit.state.load, TeacherCoursesLoad.ready);
    expect(cubit.state.failure, isNull);
  });

  test('l\'adresse ouvre un cours et sa sous-branche, ensemble', () async {
    await cubit.load();
    cubit.follow(
      view: TeacherCoursesView.late,
      courseId: 'maths',
      branchId: 'l1',
    );
    expect(cubit.state.course, data.courses.single);
    expect(cubit.state.branchId, 'l1');
    cubit.follow(view: TeacherCoursesView.all, branchId: 'l1');
    expect(cubit.state.course, isNull);
    expect(cubit.state.branchId, isNull);
  });

  test('un chapitre enregistré se montre hors du filtre', () async {
    await cubit.load();
    cubit
      ..openCourse('maths')
      ..showBranch('l2');
    await cubit.show('c9');
    expect(cubit.state.branchId, isNull);
    expect(cubit.state.flash, (id: 1, chapterId: 'c9'));
    await cubit.show('c9');
    expect(cubit.state.flash!.id, 2);
  });
}
