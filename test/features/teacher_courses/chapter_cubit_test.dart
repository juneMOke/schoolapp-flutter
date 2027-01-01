import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left, Right, unit;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/chapitre_children_repository.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/repositories/teacher_courses_repository.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/chapter_cubit.dart';

import '../school_programmes/programmes_fixture.dart';

class _Repository extends Mock implements TeacherCoursesRepository {}

class _Children extends Mock implements ChapitreChildrenRepository {}

class _Signals extends Mock implements ResourceSyncSignals {}

OpenChapter _open({List<String> strategies = const []}) {
  final programme = SchoolProgrammesWire.detail(detailJson());
  return OpenChapter(
    course: TeacherCourse(
      programme: programme,
      yearId: 'y',
      courses: const [],
      classChapters: const {},
      mine: const {},
      tones: const {},
    ),
    chapter: programme.chapter('c3')!,
    sheet: ChapterSheet(strategies: strategies),
  );
}

void main() {
  late _Repository repository;
  late _Signals signals;
  late ChapterCubit cubit;
  late void Function() changed;
  late Either<Failure, OpenChapter> answer;

  setUpAll(() => registerFallbackValue(_open()));

  setUp(() {
    repository = _Repository();
    signals = _Signals();
    answer = Right(_open());
    when(() => signals.watch(any())).thenAnswer((i) {
      changed = i.positionalArguments.single as void Function();
      return () {};
    });
    when(signals.pull).thenAnswer((_) async {});
    when(
      () => repository.chapter('maths', 'c3'),
    ).thenAnswer((_) async => answer);
    cubit = ChapterCubit(
      repository: repository,
      children: _Children(),
      source: signals,
      courseId: 'maths',
      chapterId: 'c3',
      newId: () => 'n',
      clock: () => opToday,
    );
  });
  tearDown(() => cubit.close());

  test('ce qui arrive du serveur se relit tout seul', () async {
    await cubit.load();
    expect(cubit.state.open!.sheet.strategies, isEmpty);
    answer = Right(_open(strategies: const ['Jeu de rôle']));
    changed();
    await pumpEventQueue();
    expect(cubit.state.open!.sheet.strategies, ['Jeu de rôle']);
  });

  test(
    'une relecture ratée garde l\'écran ; un chapitre retiré le quitte',
    () async {
      await cubit.load();
      answer = const Left(StorageFailure('x'));
      changed();
      await pumpEventQueue();
      expect(cubit.state.open, isNotNull);
      answer = const Left(NotFoundFailure('x'));
      changed();
      await pumpEventQueue();
      expect(cubit.state.gone, isTrue);
    },
  );

  test('une lecture lente ne recouvre pas la suivante', () async {
    final slow = Completer<Either<Failure, OpenChapter>>();
    when(
      () => repository.chapter('maths', 'c3'),
    ).thenAnswer((_) => slow.future);
    final first = cubit.load();
    when(
      () => repository.chapter('maths', 'c3'),
    ).thenAnswer((_) async => Right(_open(strategies: const ['Récente'])));
    await cubit.load();
    slow.complete(Right(_open(strategies: const ['Ancienne'])));
    await first;
    expect(cubit.state.open!.sheet.strategies, ['Récente']);
  });

  test('un geste raté le dit ; sans chapitre lu, aucun geste', () async {
    expect(await cubit.mark('c3-1', {'a'}), isA<NotFoundFailure>());
    verifyNever(
      () => repository.markLesson(
        any(),
        any(),
        classroomIds: any(named: 'classroomIds'),
        reason: any(named: 'reason'),
      ),
    );
    await cubit.load();
    when(
      () => repository.markLesson(
        any(),
        any(),
        classroomIds: any(named: 'classroomIds'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async => const Left(StorageFailure('x')));
    expect(await cubit.mark('c3-1', {'a'}), isA<StorageFailure>());
  });

  test('une fois supprimé, le chapitre ne se relit plus', () async {
    await cubit.load();
    when(
      () => repository.deleteChapter('c3'),
    ).thenAnswer((_) async => const Right(unit));
    expect(await cubit.delete(), isNull);
    answer = const Left(NotFoundFailure('x'));
    changed();
    await pumpEventQueue();
    expect(cubit.state.gone, isFalse);
  });
}
