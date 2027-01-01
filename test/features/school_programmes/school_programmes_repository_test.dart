import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_repository_impl.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/untreated_lesson.dart';

import 'programmes_fixture.dart';

class _Server implements HttpClientAdapter {
  Object? answer;
  late RequestOptions asked;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    asked = options;
    return ResponseBody.fromString(
      jsonEncode(answer),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  late _Server server;
  late SchoolProgrammesRepositoryImpl repository;
  const root = '/api/v1/academics/programmes';

  setUp(() {
    server = _Server();
    repository = SchoolProgrammesRepositoryImpl(
      dio: Dio(BaseOptions(baseUrl: 'http://ecole.test'))
        ..httpClientAdapter = server,
      extras: const {'requiredAuth': true},
    );
  });

  group('lecture', () {
    test('la liste, sans niveau demandé', () async {
      server.answer = overviewJson();
      final overview = (await repository.overview(
        academicYearId: 'y',
      )).getOrElse(() => throw StateError('échec'));
      expect(server.asked.path, root);
      expect(server.asked.queryParameters, {'academicYearId': 'y'});
      expect(server.asked.extra['requiredAuth'], true);
      expect(overview.level?.name, '7e CTEB');
      expect(overview.lateOnes.map((p) => p.id), ['maths']);
      expect(overview.untreated, 1);
      expect(overview.programmes.map(overview.domainIndex), [0, 1, 2]);
      final maths = overview.programmes.first;
      // Deux branches, un seul enseignant : cité une fois.
      expect(maths.of('a')!.teachers.length, 1);
      expect(maths.of('c')!.idle, isTrue);
    });

    test('un programme : périodes rangées, chapitres comptés', () {
      final detail = opDetail;
      expect(detail.periods.map((p) => p.id), ['p1', 'p2', 'p3']);
      expect(detail.periods.first.closed, isTrue);
      expect(detail.summary.chapters, 6);
      expect(detail.summary.lessons, 24);
      expect(detail.chapter('c6')!.ofSchool, isFalse);
      expect(detail.chapter('c6')!.of('c'), isNull);
      final lesson = detail.chapter('c3')!.lessons[2];
      expect(lesson.of('a').progress, LessonProgress.untreated);
      expect(lesson.of('a').reason, 'manque de temps');
      expect(lesson.of('c').progress, LessonProgress.coming);
      expect(lesson.used, isTrue);
    });

    test('sans version, un programme est illisible', () {
      expect(
        () =>
            SchoolProgrammesWire.detail({...detailJson()}..remove('revision')),
        throwsFormatException,
      );
    });

    test('les leçons non traitées', () {
      expect(opUntreated.waiting.length, 2);
      expect(opUntreated.seen.map((l) => l.decision), [
        UntreatedDecision.accepted,
        UntreatedDecision.redo,
      ]);
      expect(opUntreated.waiting.first.chapterRank, 2);
    });
  });

  group('gestes', () {
    setUp(() => server.answer = detailJson());

    test('un chapitre neuf, puis modifié', () async {
      await repository.saveChapter(
        opDetail,
        draft: (
          branchId: 'l1',
          title: 'Équations',
          periodId: 'p3',
          lessons: [(id: null, title: 'Une', goal: null, code: null)],
        ),
      );
      expect(server.asked.method, 'POST');
      expect(server.asked.path, '$root/maths/chapitres');
      expect(server.asked.data, {
        'revision': 4,
        'ligneBaremeId': 'l1',
        'titre': 'Équations',
        'sousPeriodeId': 'p3',
        'lecons': [
          {'titre': 'Une', 'objectif': null, 'code': null},
        ],
      });
      await repository.saveChapter(
        opDetail,
        chapterId: 'c4',
        draft: (
          branchId: 'l1',
          title: 'T',
          periodId: 'p2',
          lessons: [(id: 'c4-1', title: 'Une', goal: 'G', code: 'C')],
        ),
      );
      expect(server.asked.method, 'PUT');
      expect(server.asked.path, '$root/maths/chapitres/c4');
      expect((server.asked.data as Map)['lecons'], [
        {'id': 'c4-1', 'titre': 'Une', 'objectif': 'G', 'code': 'C'},
      ]);
    });

    test('supprimer, adopter, ordonner portent la version', () async {
      await repository.deleteChapter(opDetail, 'c4');
      expect(server.asked.method, 'DELETE');
      expect(server.asked.queryParameters, {'revision': 4});
      await repository.adoptChapter(opDetail, 'c6');
      expect(server.asked.path, '$root/maths/chapitres/c6/adoption');
      expect(server.asked.data, {'revision': 4});
      await repository.saveOrder(
        opDetail,
        chapters: [(id: 'c1', periodId: null)],
        message: 'Bonjour',
      );
      expect(server.asked.path, '$root/maths/ordre');
      expect(server.asked.data, {
        'revision': 4,
        'chapitres': [
          {'id': 'c1', 'sousPeriodeId': null},
        ],
        'message': 'Bonjour',
      });
    });

    test('répondre à une leçon non traitée', () async {
      server.answer = (untreatedJson()['dejaVues']! as List).last;
      final lesson = opUntreated.waiting.first;
      final answered = await repository.decide(
        lesson,
        UntreatedDecision.redo,
        message: 'À reprendre',
      );
      expect(answered.isRight(), isTrue);
      expect(
        server.asked.path,
        '$root/lecons-non-traitees/${lesson.lessonId}/${lesson.courseId}',
      );
      expect(server.asked.data, {
        'decision': 'REPRISE_DEMANDEE',
        'message': 'À reprendre',
      });
    });
  });
}
