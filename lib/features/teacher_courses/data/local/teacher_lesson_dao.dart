import 'dart:convert';

import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_rows.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/lesson_gesture_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_dao.dart'
    show Writer;
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/lesson_block.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les gestes de l'enseignant sur ses leçons et ses objectifs, chacun avec
/// son envoi, et leurs accusés. Un geste remplace celui du même objet encore
/// en attente.
class TeacherLessonDao {
  final Database _db;

  const TeacherLessonDao(this._db);

  /// « Ne pas traiter » ([reason] donné) ou « Remettre » ([reason] nul) la
  /// leçon dans chacun des [coursIds].
  Future<void> mark(
    String lessonId, {
    required String chapterId,
    required List<String> coursIds,
    required String? reason,
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final now = EpochIsoHelper.toIso(nowMs);
    for (final coursId in coursIds) {
      final id = LessonGesture.markId(lessonId, coursId);
      final row = await _row(txn, LessonGesture.mark, id, writer.uid);
      // Comme au serveur : la réponse de la direction vaut pour ce motif.
      final answered = reason != null && row?['motif'] == reason;
      await _put(txn, LessonGesture.mark, id, writer.uid, row, {
        'cours_id': coursId,
        'lecon_id': lessonId,
        'non_traitee': reason == null ? 0 : 1,
        'motif': reason,
        'marquee_le': reason == null ? null : now,
        if (!answered) ...{
          'decision': null,
          'decision_message': null,
          'decision_par': null,
          'decision_le': null,
        },
        ..._pending(now, nowMs),
      });
      await _enqueue(
        txn,
        LessonGesture.mark,
        LessonGesturePayload(
          chapterId: chapterId,
          key: id,
          target: '$lessonId/$coursId',
          body: {
            'nonTraitee': reason != null,
            'motif': reason,
            'clientUpdatedAt': now,
          },
        ),
        writer,
        nowMs,
      );
    }
  });

  /// Coche ou décoche un objectif pour un cours. Le chapitre de la classe le
  /// retient aussi : le journal y lit le premier objectif non atteint.
  Future<void> setGoal(
    String goalId, {
    required String chapterId,
    required String coursId,
    required String classChapterId,
    required bool reached,
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final now = EpochIsoHelper.toIso(nowMs);
    final id = LessonGesture.goalId(goalId, coursId);
    final row = await _row(txn, LessonGesture.goal, id, writer.uid);
    await _put(txn, LessonGesture.goal, id, writer.uid, row, {
      'cours_id': coursId,
      'chapitre_id': chapterId,
      'objectif_id': goalId,
      'atteint': reached ? 1 : 0,
      ..._pending(now, nowMs),
    });
    final copy = (await txn.query(
      ProgrammeTables.chapitre,
      columns: ['objectifs_json'],
      where: 'id = ?',
      whereArgs: [classChapterId],
    )).firstOrNull;
    if (copy?['objectifs_json'] case final String json) {
      await txn.update(
        ProgrammeTables.chapitre,
        {
          'objectifs_json': jsonEncode([
            for (final g in (jsonDecode(json) as List).whereType<Map>())
              g['id'] == goalId ? {...g, 'atteint': reached} : g,
          ]),
        },
        where: 'id = ?',
        whereArgs: [classChapterId],
      );
    }
    await _enqueue(
      txn,
      LessonGesture.goal,
      LessonGesturePayload(
        chapterId: chapterId,
        key: id,
        target: '$goalId/$coursId',
        body: {
          'chapitreId': chapterId,
          'atteint': reached,
          'clientUpdatedAt': now,
        },
      ),
      writer,
      nowMs,
    );
  });

  /// Enregistre le contenu d'une leçon ; vide, elle n'est plus rédigée.
  Future<void> saveContent(
    String lessonId, {
    required String chapterId,
    required List<LessonBlock> blocks,
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final now = EpochIsoHelper.toIso(nowMs);
    final blocs = [
      for (final b in blocks)
        if (!b.isEmpty) b.toJson(),
    ];
    final row = await _row(txn, LessonGesture.content, lessonId, writer.uid);
    await _put(txn, LessonGesture.content, lessonId, writer.uid, row, {
      'blocs_json': jsonEncode(blocs),
      ..._pending(now, nowMs),
    });
    await _enqueue(
      txn,
      LessonGesture.content,
      LessonGesturePayload(
        chapterId: chapterId,
        key: lessonId,
        target: lessonId,
        body: {'blocs': blocs, 'clientUpdatedAt': now},
      ),
      writer,
      nowMs,
    );
  });

  /// Accusé : la ligne envoyée est au serveur, qui rend la version retenue.
  /// Une saisie faite pendant le vol reste en attente.
  Future<void> applyAck(
    LessonGesture gesture,
    LessonGesturePayload sent, {
    required String? uid,
    required Object? kept,
    required int nowMs,
  }) async {
    await _settle(gesture, sent, uid, {
      'sync_status': SyncState.synced.dbValue,
      'sync_error_code': null,
      'updated_at': nowMs,
    });
    final writer = TeacherProgrammePullWriter(_db);
    switch (gesture) {
      case LessonGesture.mark:
        if (LeconSuiviDto.tryParse(kept) case final dto?) {
          await writer.applySuivis([dto], nowMs: nowMs);
        }
      case LessonGesture.goal:
        if (ObjectifAtteintDto.tryParse(kept) case final dto?) {
          await writer.applyAtteints([dto], nowMs: nowMs);
        }
      case LessonGesture.content:
        if (LeconVersionDto.tryParse(kept) case final dto?) {
          await writer.applyVersions([dto], ownerUid: uid, nowMs: nowMs);
        }
    }
  }

  Future<void> markRejected(
    LessonGesture gesture,
    LessonGesturePayload sent, {
    required String? uid,
    required String code,
    required int nowMs,
  }) => _settle(gesture, sent, uid, {
    'sync_status': SyncState.syncError.dbValue,
    'sync_error_code': code,
    'updated_at': nowMs,
  });

  Future<void> _settle(
    LessonGesture gesture,
    LessonGesturePayload sent,
    String? uid,
    Map<String, Object?> values,
  ) => _db.update(
    gesture.table,
    values,
    where: '${_where(gesture)} AND client_updated_at IS ?',
    whereArgs: [..._args(gesture, sent.key, uid), sent.clientUpdatedAt],
  );

  static String _where(LessonGesture g) =>
      '${g.keyColumn} = ?${g.owned ? ' AND owner_uid = ?' : ''}';

  static List<Object?> _args(LessonGesture g, String key, String? uid) => [
    key,
    if (g.owned) ownerKey(uid),
  ];

  static Future<Map<String, Object?>?> _row(
    DatabaseExecutor txn,
    LessonGesture g,
    String key,
    String? uid,
  ) async => (await txn.query(
    g.table,
    where: _where(g),
    whereArgs: _args(g, key, uid),
  )).firstOrNull;

  static Future<void> _put(
    DatabaseExecutor txn,
    LessonGesture g,
    String key,
    String? uid,
    Map<String, Object?>? row,
    Map<String, Object?> columns,
  ) => row == null
      ? txn.insert(g.table, {
          g.keyColumn: key,
          if (g.owned) 'owner_uid': ownerKey(uid),
          ...columns,
        })
      : txn.update(
          g.table,
          columns,
          where: _where(g),
          whereArgs: _args(g, key, uid),
        );

  static Map<String, Object?> _pending(String now, int nowMs) => {
    'client_updated_at': now,
    'sync_status': SyncState.pendingSync.dbValue,
    'sync_error_code': null,
    'updated_at': nowMs,
  };

  static Future<void> _enqueue(
    DatabaseExecutor txn,
    LessonGesture gesture,
    LessonGesturePayload payload,
    Writer writer,
    int nowMs,
  ) => enqueueOutboxGesture(
    txn,
    entryId: gesture.entry(payload.key, writer.uid),
    type: gesture.type,
    aggregateId: payload.chapterId,
    payload: payload.toJson(),
    schoolId: writer.schoolId,
    authorId: writer.uid,
    nowMs: nowMs,
  );
}
