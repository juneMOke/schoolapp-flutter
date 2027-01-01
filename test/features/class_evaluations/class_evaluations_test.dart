import 'dart:async';

import 'package:dartz/dartz.dart' show Either, Left, Right;
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_repository_impl.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/course_evaluations.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/repositories/class_evaluations_repository.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';

import 'class_evaluations_bodies.dart';

class _Dio extends Mock implements Dio {}

class _Repository extends Mock implements ClassEvaluationsRepository {}

class _Signals extends Mock implements ResourceSyncSignals {}

TimetableClassOption _class(String id) => TimetableClassOption(
  classroomId: id,
  name: id,
  levelCode: '7',
  levelName: '7e',
  cycleCode: 'CTEB',
  cycleName: 'CTEB',
);

void main() {
  setUpAll(() => registerFallbackValue(Options()));

  group('lecture du serveur', () {
    test('une classe', () {
      final data = ClassEvaluationsWire.classroom(ceClassroomBody());
      expect(
        (data.name, data.students, data.average, data.graded, data.total),
        ('7e CTEB A', 18, 59.2, 56, 68),
      );
      expect(data.periodLabel, 'Période 2');
      final course = data.courses.single;
      expect((course.flagged, course.delta, course.stopped), (4, -3.5, false));
      expect(course.latest.single.marksPublished, isTrue);
      final alert = data.inDifficulty.single.alerts.single;
      expect(alert.reasons, {AlertReason.below50, AlertReason.drop});
      expect(data.inDifficulty.single.inManyCourses, isFalse);
      expect(data.upcoming.single.evaluation.type, TypeEvaluation.devoir);
      expect(data.upcoming.single.evaluation.average, isNull);
    });

    test('un cours, sa courbe et son classement', () {
      final body = ceCourseBody();
      (body['eleves'] as List)
        ..insert(0, {'id': 'z', 'nom': 'Aziza', 'rang': null})
        ..add({'id': 'p', 'nom': 'Zola', 'rang': 1, 'pourcentage': 80});
      ((body['periodes'] as List).single['evaluations'] as List).add({
        'id': 'e0',
        'type': 'DEVOIR',
        'date': '2027-01-20',
        'moyenne': null,
      });
      final data = ClassEvaluationsWire.course(body);
      expect(data.periods.single.current, isTrue);
      expect(data.periods.single.evaluations, hasLength(2));
      expect(data.curve, hasLength(1));
      expect(data.ranking.map((s) => s.name), [
        'Zola',
        'Kabeya Mwamba Jean',
        'Aziza',
      ]);
      expect(data.students[1].marks.values.single, (
        percent: 45.0,
        status: StatutNote.notee,
      ));
    });

    test('une évaluation', () {
      final data = ClassEvaluationsWire.evaluation(ceSheetBody());
      expect((data.version, data.minutes, data.period), (4, 30, 'Période 2'));
      expect(data.chapters, ['Équations']);
      expect(data.questions.single.reponseAttendue, 'x = 2');
      expect(data.line.marksPublished, isTrue);
      expect(data.subjectPublished, isNull);
      expect(data.results!.buckets, hasLength(10));
      expect(data.results!.buckets.reduce((a, b) => a + b), 17);
      expect(data.comparedTo, 'Devoir 1');
      expect(data.students.single.delta, -5);
    });

    test(
      'motif inconnu ignoré, ligne illisible écartée, corps vide refusé',
      () {
        final body = ceClassroomBody();
        (body['cours'] as List).add({'id': 'sans nom'});
        (((body['eleves'] as List).single['cours'] as List).single
            as Map)['motifs'] = [
          'NOUVEAU',
          'ABSENCES',
        ];
        final data = ClassEvaluationsWire.classroom(body);
        expect(data.courses, hasLength(1));
        expect(data.inDifficulty.single.alerts.single.reasons, {
          AlertReason.absences,
        });
        for (final read in [
          ClassEvaluationsWire.classroom,
          ClassEvaluationsWire.course,
          ClassEvaluationsWire.evaluation,
        ]) {
          expect(() => read(null), throwsFormatException);
        }
      },
    );

    test('les trois adresses', () async {
      final dio = _Dio();
      final bodies = {
        '/api/v1/academics/classes/k/evaluations': ceClassroomBody(),
        '/api/v1/academics/cours/c/evaluations/suivi': ceCourseBody(),
        '/api/v1/academics/evaluations/e/suivi': ceSheetBody(),
      };
      when(
        () => dio.get<Object?>(any(), options: any(named: 'options')),
      ).thenAnswer((call) async {
        final path = call.positionalArguments.first as String;
        return Response(
          requestOptions: RequestOptions(path: path),
          data: bodies[path],
        );
      });
      final repository = ClassEvaluationsRepositoryImpl(
        dio: dio,
        extras: const {},
      );
      expect((await repository.classroom('k')).isRight(), isTrue);
      expect((await repository.course('c')).isRight(), isTrue);
      expect((await repository.evaluation('e')).isRight(), isTrue);
    });
  });

  group('les trois niveaux', () {
    late _Repository repository;
    late List<TimetableClassOption> classes;
    final classroom = ClassEvaluationsWire.classroom(ceClassroomBody());
    final course = ClassEvaluationsWire.course(ceCourseBody());
    final sheet = ClassEvaluationsWire.evaluation(ceSheetBody());

    setUp(() {
      repository = _Repository();
      classes = [_class('k1'), _class('k2')];
      when(
        () => repository.classroom(any()),
      ).thenAnswer((_) async => Right(classroom));
      when(
        () => repository.course(any()),
      ).thenAnswer((_) async => Right(course));
      when(
        () => repository.evaluation(any()),
      ).thenAnswer((_) async => Right(sheet));
    });

    ClassEvaluationsCubit build([ResourceSyncSignals? source]) {
      final cubit = ClassEvaluationsCubit(
        repository: repository,
        classes: () async => classes,
        source: source,
      );
      addTearDown(cubit.close);
      return cubit;
    }

    test('on descend jusqu’à une évaluation, puis on remonte', () async {
      final cubit = build();
      await cubit.load();
      expect(cubit.state.classroomId, 'k1');
      expect(cubit.state.classroomLevel.data, classroom);

      cubit.openCourse('c');
      await pumpEventQueue();
      expect(cubit.state.courseLevel.data, course);

      cubit.openEvaluation('e', courseId: 'c');
      await pumpEventQueue();
      expect(cubit.state.sheetLevel.data, sheet);
      expect(cubit.state.shownSheetTab, SheetTab.results);

      cubit.back();
      await pumpEventQueue();
      expect((cubit.state.evaluationId, cubit.state.courseId), (null, 'c'));
      cubit.back();
      await pumpEventQueue();
      expect(cubit.state.courseId, isNull);
      verify(() => repository.classroom('k1')).called(2);
    });

    test('un lien ouvre l’évaluation sans lire la classe', () async {
      final cubit = build()
        ..follow(
          classroomId: 'k2',
          view: ClassView.courses,
          courseId: 'c',
          courseTab: CourseTab.evaluations,
          evaluationId: 'e',
          sheetTab: SheetTab.marks,
        );
      await pumpEventQueue();
      expect(cubit.state.sheetLevel.data, sheet);
      expect(cubit.state.shownSheetTab, SheetTab.marks);
      verifyNever(() => repository.classroom(any()));
      // Le cours se lit derrière, pour la courbe de l'année.
      verify(() => repository.course(sheet.courseId)).called(1);
    });

    test('une adresse sans cours n’ouvre pas d’évaluation', () async {
      final cubit = build()
        ..follow(
          classroomId: null,
          view: ClassView.students,
          courseId: null,
          courseTab: CourseTab.evaluations,
          evaluationId: 'e',
          sheetTab: null,
        );
      await cubit.load();
      expect(cubit.state.evaluationId, isNull);
      expect(cubit.state.classroomLevel.data, classroom);
    });

    test('la réponse d’une classe quittée est ignorée', () async {
      final slow = Completer<Either<Failure, ClassEvaluations>>();
      when(() => repository.classroom('k1')).thenAnswer((_) => slow.future);
      when(
        () => repository.classroom('k2'),
      ).thenAnswer((_) async => const Left(NetworkFailure('x')));
      final cubit = build();
      unawaited(cubit.load());
      await pumpEventQueue();
      cubit.selectClass('k2');
      await pumpEventQueue();
      slow.complete(Right(classroom));
      await pumpEventQueue();
      expect(cubit.state.classroomLevel.load, LevelLoad.failure);
    });

    test(
      'ouvert avant les classes, l’écran se remplit à leur arrivée',
      () async {
        final signals = _Signals();
        late void Function() pulled;
        when(
          () => signals.watch(any(), onFlush: any(named: 'onFlush')),
        ).thenAnswer((call) {
          pulled = call.positionalArguments.first as void Function();
          return () {};
        });
        when(signals.pull).thenAnswer((_) async {});
        classes = [];
        final cubit = build(signals);
        await cubit.load();
        expect(cubit.state.classroomId, isNull);
        classes = [_class('k1')];
        pulled();
        await pumpEventQueue();
        expect(cubit.state.classroomLevel.data, classroom);
      },
    );
  });
}
