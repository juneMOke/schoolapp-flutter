import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_chapter_outbox_handlers.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_sync_api.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';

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
  const id = '33333333-3333-4333-8333-333333333333';
  const writer = (uid: 'u1', schoolId: 's1');
  final user = CurrentUserContext()..set('u1', schoolId: 's1');
  late TeacherCoursesWorld w;
  late TeacherChapterDao dao;
  late _MockApi api;
  late int ids;

  setUp(() async {
    w = await TeacherCoursesWorld.open();
    await w.programme();
    dao = TeacherChapterDao(db: w.db, blobs: FakeProgrammeBlobs());
    api = _MockApi();
    ids = 0;
  });
  tearDown(() => w.db.close());

  const draft = TeacherChapterDraft(
    branchId: 'alg',
    title: 'Révisions',
    periodId: 'p1',
    lessons: ['Additions', 'Soustractions'],
    goals: ['Compter vite'],
    strategies: ['Travail de groupe'],
  );

  Future<Map<String, String>> save([
    TeacherChapterDraft d = draft,
    int at = 1000,
  ]) => dao.save(
    d,
    id: id,
    programmeId: 'prog',
    coursIds: const [a, b],
    newId: () => 'neuf-${++ids}',
    writer: writer,
    nowMs: at,
  );

  Future<Map<String, Object?>> row(
    String table,
    String key, [
    String column = 'id',
  ]) async =>
      (await w.db.query(table, where: '$column = ?', whereArgs: [key])).single;

  Future<OutboxEntry> entry(String entryId) async =>
      OutboxEntry.fromMap(await row(OutboxDao.table, entryId));

  Future<OutboxDispatchResult> sendChapter() async =>
      TeacherChapterOutboxHandler(
        api: api,
        dao: dao,
        currentUser: user,
        now: () => 5000,
      ).dispatch(await entry(TeacherChapterOutbox.chapterEntry(id)));

  Future<OutboxDispatchResult> sendPreparation() async =>
      PreparationOutboxHandler(
        api: api,
        dao: dao,
        currentUser: user,
        now: () => 5000,
      ).dispatch(await entry(TeacherChapterOutbox.preparationEntry(id, 'u1')));

  void accept(Map<String, String> chapters, {String title = 'Révisions'}) =>
      when(() => api.saveChapter(any())).thenAnswer(
        (_) async => ProgrammeChapitreDto.parse({
          'id': id,
          'programmeId': 'prog',
          'ligneBaremeId': 'alg',
          'ordre': 2,
          'titre': title,
          'sousPeriodeId': 'p1',
          'origine': 'ENSEIGNANT',
          'auteur': {'id': 't1', 'nom': 'A. B.'},
          'clientUpdatedAt': '1970-01-01T00:00:01Z',
          'exemplaires': [
            for (final e in chapters.entries)
              {'coursId': e.key, 'chapitreId': e.value},
          ],
          'lecons': [
            {'id': 'neuf-1', 'ordre': 1, 'titre': 'Additions'},
          ],
        }),
      );

  test('ajouté, il est lisible par l’écran, le journal et la file', () async {
    final chapters = await save();
    // L'id des exemplaires est celui que le serveur calculera (RFC 4122 v5).
    expect(chapters[a], TeacherChapterOutbox.classChapterId(id, a));
    expect(chapters[a], isNot(chapters[b]));
    for (final MapEntry(:key, :value) in chapters.entries) {
      final copy = await row('chapitre', value);
      expect(copy['cours_id'], key);
      expect(copy['server_known'], 0);
      expect(copy['objectifs_json'], contains('Compter vite'));
    }
    final course = (await w.reader().read(
      today: TeacherCoursesWorld.today,
    )).courses.single;
    expect(course.mine, {id});
    expect(course.unsent[id]?.state, RecordSyncState.pending);
    expect(
      [for (final c in course.programme.chapters) c.id],
      ['ch1', id, 'ch2', 'ch3'],
    );
    final body = jsonDecode(
      (await entry(TeacherChapterOutbox.chapterEntry(id))).payload,
    );
    expect(body['coursIds'], [a, b]);
    expect(body['authorId'], 'u1');
    expect([for (final l in body['lecons']) l['titre']], draft.lessons);
  });

  test('accusé : le chapitre et ses exemplaires sont au serveur', () async {
    final chapters = await save();
    accept(chapters);
    expect(await sendChapter(), isA<OutboxDispatchResult>());
    expect((await row('programme_chapitre', id))['sync_status'], 'SYNCED');
    expect((await row('programme_chapitre', id))['server_known'], 1);
    for (final copy in chapters.values) {
      expect((await row('chapitre', copy))['server_known'], 1);
      expect((await row('chapitre', copy))['sync_status'], 'SYNCED');
    }
  });

  test('modifié pendant l’envoi : la saisie reste et repartira', () async {
    final chapters = await save();
    final sent = await entry(TeacherChapterOutbox.chapterEntry(id));
    accept(chapters, title: 'Ancien titre');
    await save(
      const TeacherChapterDraft(
        id: id,
        branchId: 'alg',
        title: 'Nouveau titre',
        periodId: 'p1',
        lessons: ['Additions'],
      ),
      2000,
    );
    await TeacherChapterOutboxHandler(
      api: api,
      dao: dao,
      currentUser: user,
    ).dispatch(sent);
    final after = await row('programme_chapitre', id);
    expect(after['titre'], 'Nouveau titre');
    expect(after['sync_status'], 'PENDING_SYNC');
    expect(after['server_known'], 1);
  });

  test('refusé : à corriger partout, puis corrigé ou retiré', () async {
    final chapters = await save();
    when(
      () => api.saveChapter(any()),
    ).thenThrow(_dio(422, 'SOUS_PERIODE_MISMATCH'));
    await sendChapter();
    final refused = await row('programme_chapitre', id);
    expect(refused['sync_status'], 'SYNC_ERROR');
    expect(refused['sync_error_code'], 'SOUS_PERIODE_MISMATCH');
    expect((await row('chapitre', chapters[a]!))['sync_status'], 'SYNC_ERROR');

    final back = (await dao.draftOf(id, uid: 'u1'))!;
    expect(back.goals, draft.goals);
    expect(back.strategies, draft.strategies);
    // Une leçon gardée garde son id : une séance peut la citer.
    final before = jsonDecode(refused['lecons_json']! as String) as List;
    await save(back, 3000);
    final after =
        jsonDecode(
              (await row('programme_chapitre', id))['lecons_json']! as String,
            )
            as List;
    expect(after, before);

    await dao.discard(id, uid: 'u1');
    expect(await w.db.query('chapitre'), isEmpty);
    expect(await w.db.query('chapitre_preparation'), isEmpty);
    expect(await w.db.query(OutboxDao.table), isEmpty);
  });

  test('un chapitre que le serveur connaît ne se retire pas ainsi', () async {
    accept(await save());
    await sendChapter();
    await dao.discard(id, uid: 'u1');
    expect(await row('programme_chapitre', id), isNotEmpty);
  });

  test('la préparation attend son chapitre', () async {
    final chapters = await save();
    when(() => api.savePreparation(any(), any())).thenAnswer((_) async => null);
    await sendPreparation();
    verifyNever(() => api.savePreparation(any(), any()));
    accept(chapters);
    await sendChapter();
    await sendPreparation();
    final body =
        verify(() => api.savePreparation(id, captureAny())).captured.single
            as Map<String, Object?>;
    expect(body.keys, isNot(contains('chapitreId')));
    expect(body['strategies'], draft.strategies);
    expect(
      (await row('chapitre_preparation', id, 'chapitre_id'))['sync_status'],
      SyncState.synced.dbValue,
    );
  });

  test('une coupure se rejoue sans rien marquer', () async {
    await save();
    when(() => api.saveChapter(any())).thenThrow(_dio(503));
    await sendChapter();
    expect(
      (await row('programme_chapitre', id))['sync_status'],
      'PENDING_SYNC',
    );
  });
}
