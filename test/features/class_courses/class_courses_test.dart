import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_repository_impl.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_wire.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

import 'class_courses_fixture.dart';

class _Dio extends Mock implements Dio {}

class _Signals extends Mock implements ResourceSyncSignals {}

void main() {
  setUpAll(() => registerFallbackValue(Options()));

  group('lecture du serveur', () {
    test('une classe, ses domaines et ses cours', () {
      final data = ClassCoursesWire.courses(ccBody());
      expect((data.name, data.students, data.room), ('7e CTEB A', 18, '12'));
      expect(data.domains.map((d) => d.label), [
        'Langues',
        'Domaine des sciences',
      ]);
      final french = data.course('c1')!;
      expect(french.sessions, [
        (weekday: 1, start: '09:10'),
        (weekday: 2, start: '09:10'),
      ]);
      expect((french.toPlace, french.toAssign), (false, false));
      expect(data.course('c2')!.toAssign, isTrue);
      // Heures inconnues : à placer, et rien dans le total.
      expect(data.course('c3')!.toPlace, isTrue);
      expect(data.hours, 5);
    });

    test('un cours arrêté ne compte nulle part', () {
      final stopped = ClassCoursesWire.course({
        ...ccCourse('c', 'Chimie'),
        'arreteLe': '2027-01-05T08:00:00Z',
      });
      expect(
        (stopped.stopped, stopped.toPlace, stopped.toAssign),
        (true, false, false),
      );
    });

    test('une ligne illisible est écartée, un corps vide est une erreur', () {
      final body = ccBody();
      (((body['domaines']! as List).first as Map)['cours'] as List).add({
        'id': 'x',
      });
      expect(ClassCoursesWire.courses(body).all, hasLength(3));
      expect(() => ClassCoursesWire.courses(null), throwsFormatException);
      expect(() => ClassCoursesWire.course(null), throwsFormatException);
      expect(() => ClassCoursesWire.teachers(const {}), throwsFormatException);
    });
  });

  test('le geste part avec la version lue, un retrait part en nul', () async {
    final dio = _Dio();
    when(
      () => dio.request<Object?>(
        any(),
        data: any(named: 'data'),
        options: any(named: 'options'),
      ),
    ).thenAnswer(
      (_) async => Response(
        requestOptions: RequestOptions(),
        data: ccCourse('c1', 'Français', version: 4),
      ),
    );
    final result = await ClassCoursesRepositoryImpl(dio: dio, extras: const {})
        .assign(
          const ClassCourse(id: 'c1', version: 3, branch: 'Français'),
          teacherId: null,
          hours: 4,
        );
    expect(result.toOption().toNullable()?.version, 4);
    verify(
      () => dio.request<Object?>(
        '/api/v1/academics/cours/c1/affectation',
        data: {'teacherId': null, 'weeklyHours': 4, 'version': 3},
        options: any(named: 'options'),
      ),
    ).called(1);
  });

  group('une classe à la fois', () {
    late CoursesRepository repository;
    late ClassCoursesCubit cubit;

    setUp(() {
      repository = CoursesRepository();
      cubit = ClassCoursesCubit(
        repository: repository,
        classes: () async => ccClasses,
      );
    });
    tearDown(() => cubit.close());

    test('seule la dernière classe demandée s\'affiche', () async {
      final slow = Completer<Either<Failure, ClassCourses>>();
      when(() => repository.courses('k1')).thenAnswer((_) => slow.future);
      when(() => repository.courses('k2')).thenAnswer(
        (_) async => const Right(ClassCourses(classroomId: 'k2', name: 'B')),
      );
      final first = cubit.load();
      await pumpEventQueue();
      cubit.selectClass('k2');
      await pumpEventQueue();
      slow.complete(const Right(ClassCourses(classroomId: 'k1', name: 'A')));
      await first;
      expect(cubit.state.data?.name, 'B');
    });

    test('une adresse d\'une autre année ouvre la première classe', () async {
      when(() => repository.courses(any())).thenAnswer(
        (_) async => const Right(ClassCourses(classroomId: 'k1', name: 'A')),
      );
      cubit.follow(
        classroomId: 'ancienne',
        view: CoursesView.toAssign,
        courseId: 'inconnu',
      );
      await pumpEventQueue();
      expect(cubit.state.classroomId, 'k1');
      expect(cubit.state.view, CoursesView.toAssign);
      expect(cubit.state.courseId, isNull);
      verifyNever(() => repository.courses('ancienne'));
    });

    test('ouvert avant la première descente, il trouve ses classes', () async {
      when(() => repository.courses(any())).thenAnswer(
        (_) async => const Right(ClassCourses(classroomId: 'k1', name: 'A')),
      );
      final signals = _Signals();
      late void Function() pulled;
      var unwatched = false;
      when(() => signals.pull()).thenAnswer((_) async {});
      when(() => signals.watch(any(), onFlush: false)).thenAnswer((call) {
        pulled = call.positionalArguments.single as void Function();
        return () => unwatched = true;
      });
      var classes = const <TimetableClassOption>[];
      final early = ClassCoursesCubit(
        repository: repository,
        classes: () async => classes,
        source: signals,
      )..follow(classroomId: null, view: CoursesView.all, courseId: null);
      await early.load();
      verify(() => signals.pull()).called(1);
      expect(early.state.data, isNull);

      classes = ccClasses;
      pulled();
      await pumpEventQueue();
      expect(early.state.data?.name, 'A');

      // Une descente de plus ne recharge pas la classe ouverte.
      clearInteractions(repository);
      pulled();
      await pumpEventQueue();
      verifyNever(() => repository.courses(any()));
      await early.close();
      expect(unwatched, isTrue);
    });

    test('une relecture discrète en panne garde la liste', () async {
      when(() => repository.courses(any())).thenAnswer(
        (_) async => const Right(ClassCourses(classroomId: 'k1', name: 'A')),
      );
      await cubit.load();
      when(
        () => repository.courses(any()),
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await cubit.load(quiet: true);
      expect(cubit.state.load, CoursesLoad.ready);
      await cubit.load();
      expect(cubit.state.load, CoursesLoad.failure);
    });
  });
}
