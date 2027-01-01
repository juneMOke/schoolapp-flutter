import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/chapter_sheet_reader.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/lesson_gesture_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_lesson_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_chapter_outbox_handlers.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_sync_api.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:uuid/uuid.dart';

import '../../course_programme/programme_test_fakes.dart';
import '../teacher_courses_world.dart';

class _MockApi extends Mock implements TeacherProgrammeSyncApi {}

DioException _dio(int status, [String? code]) => DioException(
  requestOptions: RequestOptions(path: '/'),
  response: Response(
    requestOptions: RequestOptions(path: '/'),
    statusCode: status,
    data: code == null ? null : {'detailCode': code},
  ),
);

void main() {
  const a = TeacherCoursesWorld.a;
  const b = TeacherCoursesWorld.b;
  const l1 = '44444444-4444-4444-8444-444444444444';
  const l2 = '55555555-5555-4555-8555-555555555555';
  const writer = (uid: 'u1', schoolId: 's1');
  final user = CurrentUserContext()..set('u1', schoolId: 's1');
  late TeacherCoursesWorld w;
  late TeacherLessonDao lessons;
  late TeacherChapterDao chapters;
  late _MockApi api;

  setUp(() async {
    w = await TeacherCoursesWorld.open();
    await w.programme();
    await w.followed();
    await w.db.update('programme_chapitre', {
      'lecons_json': jsonEncode([
        {'id': l1, 'titre': 'Leçon 1'},
        {'id': l2, 'titre': 'Leçon 2'},
      ]),
    }, where: "id = 'ch1'");
    for (final (id, cours) in [('ch1-a', a), ('ch1-b', b)]) {
      await w.insert('chapitre', {
        'id': id,
        'cours_id': cours,
        'titre': 'Chapitre ch1',
        'server_known': 1,
        'sync_status': 'SYNCED',
      });
    }
    lessons = TeacherLessonDao(w.db);
    chapters = TeacherChapterDao(db: w.db, blobs: FakeProgrammeBlobs());
    api = _MockApi();
  });
  tearDown(() => w.db.close());

  Future<TeacherCourse> course() async => (await w.reader().read(
    today: TeacherCoursesWorld.today,
    only: 'prog',
  )).courses.single;

  Future<ChapterSheet> sheet([String chapter = 'ch1']) async =>
      ChapterSheetReader(w.db, uid: () => 'u1').read(await course(), chapter);

  Future<LessonState> stateIn(String room) async =>
      (await course()).programme.chapter('ch1')!.lessons.first.of(room);

  Future<OutboxEntry?> entry(String id) async {
    final rows = await w.db.query(
      OutboxDao.table,
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : OutboxEntry.fromMap(rows.single);
  }

  Future<OutboxDispatchResult> send(LessonGesture gesture, String key) async =>
      LessonGestureOutboxHandler(
        gesture,
        lessons: lessons,
        api: api,
        dao: chapters,
        currentUser: user,
        now: () => 9000,
      ).dispatch((await entry(gesture.entry(key, 'u1')))!);

  void answer(Map<String, dynamic> ack) =>
      when(() => api.put(any(), any())).thenAnswer((_) async => ack);

  Future<void> skip([String? reason = 'Manque de temps', int at = 1000]) =>
      lessons.mark(
        l1,
        chapterId: 'ch1',
        coursIds: const [a],
        reason: reason,
        writer: writer,
        nowMs: at,
      );

  test('ne pas traiter une leçon ne touche que la classe choisie, puis la '
      'remettre remplace l’envoi en attente', () async {
    await skip();
    expect(
      await stateIn('ca'),
      const LessonState(LessonProgress.untreated, reason: 'Manque de temps'),
    );
    expect((await stateIn('cb')).progress, isNot(LessonProgress.untreated));

    await skip(null, 2000);
    expect((await stateIn('ca')).progress, isNot(LessonProgress.untreated));
    final key = LessonGesture.markId(l1, a);
    final payload = jsonDecode(
      (await entry(LessonGesture.mark.entry(key, 'u1')))!.payload,
    );
    expect(payload['corps']['nonTraitee'], false);
    expect(await w.db.query(OutboxDao.table), hasLength(1));
  });

  test('la reprise demandée par la direction se lit, et se tait une fois la '
      'leçon reprise', () async {
    await skip();
    await w.db.update('lecon_suivi', {
      'decision': 'REPRISE_DEMANDEE',
      'decision_message': 'Le matériel est là',
    });
    expect((await sheet()).redo, [
      (lessonId: l1, classroomId: 'ca', message: 'Le matériel est là'),
    ]);

    // Le même motif redit ne change rien à la réponse reçue.
    await skip('Manque de temps', 2000);
    expect((await sheet()).redo, hasLength(1));

    await skip(null, 3000);
    expect((await sheet()).redo, isEmpty);
  });

  test('l’envoi pose l’état entier à son adresse, avec son auteur', () async {
    await skip();
    answer(const {});
    final key = LessonGesture.markId(l1, a);
    final result = await send(LessonGesture.mark, key);
    expect(result.outcome, OutboxDispatchOutcome.acked);
    final sent = verify(() => api.put(captureAny(), captureAny())).captured;
    expect(sent[0], '/api/v1/sync/academics/lecon-suivis/$l1/$a');
    expect(sent[1], {
      'nonTraitee': true,
      'motif': 'Manque de temps',
      'clientUpdatedAt': '1970-01-01T00:00:01.000Z',
      'authorId': 'u1',
    });
    final row = (await w.db.query('lecon_suivi')).single;
    expect(row['sync_status'], 'SYNCED');
  });

  test('une saisie faite pendant l’envoi reste en attente', () async {
    await skip();
    final key = LessonGesture.markId(l1, a);
    when(() => api.put(any(), any())).thenAnswer((_) async {
      await skip(null, 2000);
      return const {};
    });
    await send(LessonGesture.mark, key);
    final row = (await w.db.query('lecon_suivi')).single;
    expect(row['sync_status'], 'PENDING_SYNC');
    expect(row['non_traitee'], 0);
  });

  test('une version plus récente du serveur remplace la nôtre', () async {
    await skip();
    final key = LessonGesture.markId(l1, a);
    answer({
      'suivi': {
        'id': key,
        'coursId': a,
        'leconId': l1,
        'nonTraitee': true,
        'motif': 'Matériel absent',
        'clientUpdatedAt': '2026-10-10T08:00:00Z',
      },
      'lwwOutcome': 'SUPERSEDED',
    });
    await send(LessonGesture.mark, key);
    expect((await stateIn('ca')).reason, 'Matériel absent');
  });

  test('un chapitre ou une leçon pas encore arrivés font attendre, un refus '
      'se voit', () async {
    await skip();
    final key = LessonGesture.markId(l1, a);
    for (final code in ['CHAPITRE_NOT_YET_SYNCED', 'LECON_NOT_YET_SYNCED']) {
      when(() => api.put(any(), any())).thenThrow(_dio(409, code));
      expect(
        (await send(LessonGesture.mark, key)).outcome,
        OutboxDispatchOutcome.blocked,
      );
    }
    expect((await sheet()).refused, isFalse);
    when(
      () => api.put(any(), any()),
    ).thenThrow(_dio(422, 'CHAPITRE_COURS_MISMATCH'));
    expect(
      (await send(LessonGesture.mark, key)).outcome,
      OutboxDispatchOutcome.failed,
    );
    expect((await sheet()).refused, isTrue);

    await w.db.update('programme_chapitre', {'server_known': 0});
    expect(
      (await send(LessonGesture.mark, key)).outcome,
      OutboxDispatchOutcome.blocked,
    );
  });

  test('un objectif se coche par classe, et le journal le voit', () async {
    await chapters.savePreparation(
      'ch1',
      goals: ['Réduire', 'Comparer'],
      strategies: ['Exercices gradués'],
      newId: const Uuid().v4,
      writer: writer,
      nowMs: 1000,
    );
    final goal = (await sheet()).goals.first;
    await lessons.setGoal(
      goal.id,
      chapterId: 'ch1',
      coursId: a,
      classChapterId: 'ch1-a',
      reached: true,
      writer: writer,
      nowMs: 2000,
    );
    final read = await sheet();
    expect(read.goals.first.reachedIn, {'ca'});
    expect(read.goals.last.reachedIn, isEmpty);
    expect(read.strategies, ['Exercices gradués']);
    final copies = {
      for (final r in await w.db.query('chapitre'))
        r['id']: [
          for (final g in jsonDecode(r['objectifs_json']! as String) as List)
            g['atteint'],
        ],
    };
    expect(copies['ch1-a'], [true, false]);
    expect(copies['ch1-b'], [false, false]);

    // Corriger le texte d'un objectif garde sa coche.
    await chapters.savePreparation(
      'ch1',
      goals: ['Réduire une fraction', 'Comparer'],
      strategies: const [],
      newId: () => 'neuf',
      writer: writer,
      nowMs: 3000,
    );
    expect((await sheet()).goals.first.id, goal.id);
    expect((await sheet()).goals.first.reachedIn, {'ca'});
  });

  test('deux comptes d’une tablette préparent et rédigent la même leçon sans '
      's’effacer', () async {
    for (final uid in ['u1', 'u2']) {
      final w2 = (uid: uid, schoolId: 's1');
      await chapters.savePreparation(
        'ch1',
        goals: [uid],
        strategies: const [],
        newId: () => 'g-$uid',
        writer: w2,
        nowMs: 1000,
      );
      await lessons.saveContent(
        l1,
        chapterId: 'ch1',
        blocks: [
          LessonBlock(id: uid, type: LessonBlockType.paragraph, text: uid),
        ],
        writer: w2,
        nowMs: 1000,
      );
    }
    expect(await w.db.query(OutboxDao.table), hasLength(4));
    final read = await sheet();
    expect(read.goals.single.text, 'u1');
    expect(read.contentOf(l1).single.text, 'u1');
  });

  test(
    'un contenu garde ses types, sa réponse, et laisse les blocs vides',
    () async {
      const exercise = LessonBlock(
        id: 'x',
        type: LessonBlockType.exercise,
        text: 'Calculez [[1/2]]',
        answer: '0,5',
      );
      await lessons.saveContent(
        l1,
        chapterId: 'ch1',
        blocks: const [
          exercise,
          LessonBlock(id: 'v', type: LessonBlockType.paragraph, text: '  '),
        ],
        writer: writer,
        nowMs: 1000,
      );
      expect((await sheet()).contentOf(l1), [exercise]);
      expect((await course()).readyLessons, {l1});
      await lessons.saveContent(
        l1,
        chapterId: 'ch1',
        blocks: const [],
        writer: writer,
        nowMs: 2000,
      );
      expect((await sheet()).contents, isEmpty);
    },
  );

  test('un chapitre supprimé disparaît tout de suite, part à l’accusé, et '
      'revient si le serveur refuse', () async {
    final handler = TeacherChapterOutboxHandler(
      api: api,
      dao: chapters,
      currentUser: user,
      now: () => 9000,
    );
    Future<OutboxDispatchResult> sendDeletion() async => handler.dispatch(
      (await entry(TeacherChapterOutbox.chapterEntry('ch1')))!,
    );
    await chapters.delete('ch1', writer: writer, nowMs: 1000);
    expect((await course()).programme.chapter('ch1'), isNull);

    when(
      () => api.deleteChapter('ch1', authorId: 'u1'),
    ).thenThrow(_dio(422, 'CHAPITRE_STARTED'));
    expect((await sendDeletion()).outcome, OutboxDispatchOutcome.failed);
    expect((await course()).unsent['ch1']?.code, 'CHAPITRE_STARTED');

    await chapters.delete('ch1', writer: writer, nowMs: 2000);
    when(
      () => api.deleteChapter('ch1', authorId: 'u1'),
    ).thenAnswer((_) async {});
    expect((await sendDeletion()).outcome, OutboxDispatchOutcome.acked);
    expect(
      await w.db.query('chapitre', where: "id IN ('ch1-a', 'ch1-b')"),
      isEmpty,
    );
    expect(
      await w.db.query('programme_chapitre', where: "id = 'ch1'"),
      isEmpty,
    );
  });

  test('modifier un chapitre connu dit si la période a changé', () async {
    Future<Object?> flag(String? period, int at) async {
      await chapters.save(
        TeacherChapterDraft(
          id: 'ch1',
          branchId: 'alg',
          title: 'Chapitre ch1',
          periodId: period,
          lessons: const ['Leçon 1 corrigée', 'Leçon 2'],
        ),
        id: 'ch1',
        programmeId: 'prog',
        coursIds: const [a, b],
        newId: () => 'neuf',
        writer: writer,
        nowMs: at,
      );
      return jsonDecode(
        (await entry(TeacherChapterOutbox.chapterEntry('ch1')))!.payload,
      )['sousPeriodeModifiee'];
    }

    expect(await flag('p1', 1000), isFalse);
    // Une leçon dont le titre est corrigé reste la même leçon.
    expect(
      (await course()).programme.chapter('ch1')!.lessons.map((l) => l.id),
      [l1, l2],
    );
    expect(await flag('p2', 2000), isTrue);
    expect(await flag('p2', 3000), isTrue, reason: 'envoi encore en attente');
  });

  test('la leçon faite porte la date de sa séance, et les évaluations du '
      'chapitre leur classe', () async {
    await w.seance(
      a,
      '2026-10-05',
      chapter: 'ch1-a',
      lesson: l1,
      finished: true,
    );
    expect((await stateIn('ca')).doneOn, DateTime(2026, 10, 5));
    for (final (id, cours, chapter) in [
      ('e1', a, 'ch1-a'),
      ('e2', b, 'ch1-b'),
      ('e3', a, 'ch2-a'),
    ]) {
      await w.insert('evaluation', {
        'id': id,
        'cours_id': cours,
        'type': 'INTERROGATION',
        'titre': 'Interrogation 1',
        'chapitre_ids_json': jsonEncode([chapter]),
      });
    }
    expect(
      [for (final e in (await sheet()).evaluations) (e.id, e.classroomId)],
      [('e1', 'ca'), ('e2', 'cb')],
    );
  });
}
