import 'dart:convert';

import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/pending_evaluation_chapitres.dart';
import 'package:school_app_flutter/features/course_programme/data/local/chapitre_rows.dart';
import 'package:school_app_flutter/features/course_programme/data/local/programme_blobs.dart';
import 'package:school_app_flutter/features/course_programme/data/local/programme_purge.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_objectif.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_chapter_outbox.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// L'auteur d'une écriture et son école.
typedef Writer = ({String? uid, String? schoolId});

/// Les écritures de l'enseignant sur ses chapitres communs, et leurs accusés.
///
/// Un chapitre commun vit avec ses **exemplaires**, un par classe : ce sont
/// eux que citent le journal et les évaluations. Ils s'écrivent et
/// s'accusent toujours ensemble.
class TeacherChapterDao {
  final Database _db;
  final ProgrammeBlobs _blobs;

  const TeacherChapterDao({required Database db, required ProgrammeBlobs blobs})
    : _db = db,
      _blobs = blobs;

  /// Enregistre le chapitre [id] pour [coursIds] avec sa préparation, et met
  /// les deux envois en file. Rend l'exemplaire de chaque cours.
  Future<Map<String, String>> save(
    TeacherChapterDraft draft, {
    required String id,
    required String programmeId,
    required List<String> coursIds,
    required String Function() newId,
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final owner = ownerKey(writer.uid);
    final now = EpochIsoHelper.toIso(nowMs);
    final row = await _row(txn, id, owner);
    final lessons = _lessons(draft.lessons, row, newId);
    final classChapters = {
      for (final c in coursIds) c: TeacherChapterOutbox.classChapterId(id, c),
      if (row != null)
        for (final e in _maps(row['exemplaires_json']))
          if (coursIds.contains(e['coursId']))
            e['coursId']! as String: e['chapitreId']! as String,
    };
    final pending = {
      'sync_status': SyncState.pendingSync.dbValue,
      'sync_error_code': null,
      'client_updated_at': now,
      'updated_at': nowMs,
    };
    final columns = {
      'titre': draft.title,
      'sous_periode_id': draft.periodId,
      'ligne_bareme_id': draft.branchId,
      'lecons_json': jsonEncode(lessons),
      'exemplaires_json': jsonEncode([
        for (final e in classChapters.entries)
          {'coursId': e.key, 'chapitreId': e.value},
      ]),
      ...pending,
    };
    if (row == null) {
      await txn.insert(TeacherProgrammeTables.chapitre, {
        'id': id,
        'owner_uid': owner,
        'programme_id': programmeId,
        'ordre': await _next(
          txn,
          TeacherProgrammeTables.chapitre,
          'programme_id',
          programmeId,
        ),
        'de_l_ecole': 0,
        'server_known': 0,
        ...columns,
      });
    } else {
      await txn.update(
        TeacherProgrammeTables.chapitre,
        columns,
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, owner],
      );
    }

    final previous = (await txn.query(
      TeacherProgrammeTables.preparation,
      where: 'chapitre_id = ? AND owner_uid = ?',
      whereArgs: [id, owner],
    )).firstOrNull;
    final known = {
      for (final g in _maps(previous?['objectifs_json']))
        g['texte']: g['id']! as String,
    };
    final goals = [
      for (final g in draft.goals) {'id': known[g] ?? newId(), 'texte': g},
    ];
    await _saveExemplaires(txn, draft, classChapters, goals, pending);

    await _enqueue(
      txn,
      TeacherChapterOutbox.chapterEntry(id),
      TeacherChapterOutbox.chapterType,
      id,
      TeacherChapterPayload(
        id: id,
        coursIds: coursIds,
        branchId: draft.branchId,
        title: draft.title,
        periodId: draft.periodId,
        lessons: lessons,
        clientUpdatedAt: now,
      ).body,
      writer,
      nowMs,
    );
    if (previous == null && goals.isEmpty && draft.strategies.isEmpty) {
      return classChapters;
    }
    await txn.insert(
      TeacherProgrammeTables.preparation,
      {
        'chapitre_id': id,
        'owner_uid': owner,
        'objectifs_json': jsonEncode(goals),
        'strategies_json': jsonEncode(draft.strategies),
        ...pending,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _enqueue(
      txn,
      TeacherChapterOutbox.preparationEntry(id),
      TeacherChapterOutbox.preparationType,
      id,
      PreparationPayload(id, now, {
        'objectifs': goals,
        'strategies': draft.strategies,
        'clientUpdatedAt': now,
      }).toJson(),
      writer,
      nowMs,
    );
    return classChapters;
  });

  /// Ce qui a été saisi pour [id] ; nul, il n'est plus sur la tablette.
  Future<TeacherChapterDraft?> draftOf(
    String id, {
    required String? uid,
  }) async {
    final owner = ownerKey(uid);
    final row = await _row(_db, id, owner);
    if (row == null) return null;
    final prep = (await _db.query(
      TeacherProgrammeTables.preparation,
      where: 'chapitre_id = ? AND owner_uid = ?',
      whereArgs: [id, owner],
    )).firstOrNull;
    return TeacherChapterDraft(
      id: id,
      branchId: row['ligne_bareme_id']! as String,
      title: row['titre']! as String,
      periodId: row['sous_periode_id'] as String?,
      lessons: [
        for (final l in _maps(row['lecons_json'])) l['titre']! as String,
      ],
      goals: [
        for (final g in _maps(prep?['objectifs_json'])) g['texte']! as String,
      ],
      strategies: [
        if (prep != null)
          ...(jsonDecode(prep['strategies_json']! as String) as List)
              .whereType<String>(),
      ],
    );
  }

  /// Retire un chapitre que le serveur n'a jamais eu, avec ses exemplaires et
  /// ce qui les citait. Un chapitre qu'il connaît n'est pas touché.
  Future<void> discard(String id, {required String? uid}) async {
    final owner = ownerKey(uid);
    final files = await _db.transaction((txn) async {
      final row = await _row(txn, id, owner);
      if (row == null || row['server_known'] == 1) return const <String>[];
      final ids = _exemplaires(row);
      for (final e in ids) {
        await PendingEvaluationChapitres.detach(txn, e);
      }
      final files = await ProgrammePurge.removeChapitres(txn, ids);
      await OutboxGestures.discard(txn, [
        TeacherChapterOutbox.chapterEntry(id),
        TeacherChapterOutbox.preparationEntry(id),
      ]);
      await txn.delete(
        TeacherProgrammeTables.preparation,
        where: 'chapitre_id = ? AND owner_uid = ?',
        whereArgs: [id, owner],
      );
      await txn.delete(
        TeacherProgrammeTables.chapitre,
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, owner],
      );
      return files;
    });
    await _blobs.deleteAll(files);
  }

  /// Le serveur connaît-il le chapitre ? Nul : il n'est plus sur la tablette.
  Future<bool?> isKnown(String id, {required String? uid}) async {
    final row = await _row(_db, id, ownerKey(uid));
    return row == null ? null : row['server_known'] == 1;
  }

  Future<bool> entryReplaced(String entryId, int sentCreatedAt) =>
      OutboxGestures.replacedSince(_db, entryId, sentCreatedAt);

  /// Accusé d'un chapitre. Inchangé depuis l'envoi, il prend la version du
  /// serveur ; modifié entre-temps, seul « connu du serveur » se pose, la
  /// nouvelle version repartira. Ses exemplaires attendent ensuite leur
  /// descente pour se modifier (`server_updated_at` nul).
  Future<void> applyChapterAck(
    ProgrammeChapitreDto dto, {
    required String? uid,
    required String? sentClientUpdatedAt,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final row = await _row(txn, dto.id, ownerKey(uid));
    if (row == null) return;
    final unchanged = row['client_updated_at'] == sentClientUpdatedAt;
    await txn.update(
      TeacherProgrammeTables.chapitre,
      unchanged
          ? TeacherProgrammePullWriter.chapitreColumns(
              dto,
              programmeId: dto.programmeId ?? row['programme_id']! as String,
              nowMs: nowMs,
            )
          : {'server_known': 1},
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [dto.id, ownerKey(uid)],
    );
    for (final e in dto.exemplaires) {
      await txn.update(
        ProgrammeTables.chapitre,
        {
          'server_known': 1,
          if (unchanged) ...{
            'sync_status': SyncState.synced.dbValue,
            'sync_error_code': null,
            'updated_at': nowMs,
          },
        },
        where: 'id = ? AND server_known = 0',
        whereArgs: [e['chapitreId']],
      );
    }
  });

  /// Refus définitif : « à corriger », sur le chapitre et ses exemplaires.
  /// Rend `false` si une saisie plus récente l'a remplacé pendant le vol.
  Future<bool> markChapterRejected(
    String id, {
    required String? uid,
    required String? sentClientUpdatedAt,
    required String code,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final row = await _row(txn, id, ownerKey(uid));
    if (row == null || row['client_updated_at'] != sentClientUpdatedAt) {
      return false;
    }
    final refused = _refused(code, nowMs);
    await txn.update(
      TeacherProgrammeTables.chapitre,
      refused,
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [id, ownerKey(uid)],
    );
    for (final e in _exemplaires(row)) {
      await txn.update(
        ProgrammeTables.chapitre,
        refused,
        where: 'id = ? AND server_known = 0',
        whereArgs: [e],
      );
    }
    return true;
  });

  /// Accusé d'une préparation : le serveur a la nôtre, ou une plus récente
  /// ([kept]) qui la remplace.
  Future<void> applyPreparationAck(
    String chapterId, {
    required String? uid,
    required String? sentClientUpdatedAt,
    required PreparationDto? kept,
    required int nowMs,
  }) => _db.update(
    TeacherProgrammeTables.preparation,
    {
      'sync_status': SyncState.synced.dbValue,
      'sync_error_code': null,
      'updated_at': nowMs,
      if (kept != null) ...{
        'objectifs_json': jsonEncode(kept.objectifs),
        'strategies_json': jsonEncode(kept.strategies),
        'client_updated_at': kept.clientUpdatedAt,
        'server_updated_at': kept.serverUpdatedAt,
      },
    },
    where: 'chapitre_id = ? AND owner_uid = ? AND client_updated_at IS ?',
    whereArgs: [chapterId, ownerKey(uid), sentClientUpdatedAt],
  );

  Future<void> markPreparationRejected(
    String chapterId, {
    required String? uid,
    required String? sentClientUpdatedAt,
    required String code,
    required int nowMs,
  }) => _db.update(
    TeacherProgrammeTables.preparation,
    _refused(code, nowMs),
    where: 'chapitre_id = ? AND owner_uid = ? AND client_updated_at IS ?',
    whereArgs: [chapterId, ownerKey(uid), sentClientUpdatedAt],
  );

  /// Les objectifs et stratégies vont aussi sur chaque exemplaire : la
  /// reprise du journal les y lit, réseau ou pas.
  static Future<void> _saveExemplaires(
    DatabaseExecutor txn,
    TeacherChapterDraft draft,
    Map<String, String> classChapters,
    List<Map<String, Object?>> goals,
    Map<String, Object?> pending,
  ) async {
    for (final MapEntry(key: coursId, value: id) in classChapters.entries) {
      final fiche = {
        ...ChapitreRowMapper.ficheFields(
          titre: draft.title,
          resume: null,
          statut: ChapitreStatut.planifie.wireValue,
          seances: Chapitre.defaultSeances,
          sousPeriodeId: draft.periodId,
          objectifs: [
            for (final g in goals)
              ChapitreObjectif(
                id: g['id']! as String,
                texte: g['texte']! as String,
              ),
          ],
          strategies: draft.strategies,
          blocs: const [],
          clientUpdatedAt: pending['client_updated_at'] as String?,
        ),
        ...pending,
      };
      // Un exemplaire connu du serveur suit sa propre descente.
      final updated = await txn.update(
        ProgrammeTables.chapitre,
        fiche,
        where: 'id = ? AND server_known = 0',
        whereArgs: [id],
      );
      if (updated > 0) continue;
      await txn.insert(ProgrammeTables.chapitre, {
        'id': id,
        'cours_id': coursId,
        'ordre': await _next(
          txn,
          ProgrammeTables.chapitre,
          'cours_id',
          coursId,
        ),
        'server_known': 0,
        ...fiche,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }
  }

  /// Une leçon qui garde son titre garde son id : une séance peut la citer.
  static List<Map<String, Object?>> _lessons(
    List<String> titles,
    Map<String, Object?>? row,
    String Function() newId,
  ) {
    final known = [..._maps(row?['lecons_json'])];
    return [
      for (final title in titles)
        switch (known.indexWhere((l) => l['titre'] == title)) {
          final i when i >= 0 => known.removeAt(i),
          _ => {'id': newId(), 'titre': title},
        },
    ];
  }

  static Future<void> _enqueue(
    DatabaseExecutor txn,
    String entryId,
    String type,
    String id,
    Map<String, Object?> payload,
    Writer writer,
    int nowMs,
  ) => enqueueOutboxGesture(
    txn,
    entryId: entryId,
    type: type,
    aggregateId: id,
    payload: payload,
    schoolId: writer.schoolId,
    authorId: writer.uid,
    nowMs: nowMs,
  );

  static Future<Map<String, Object?>?> _row(
    DatabaseExecutor db,
    String id,
    String owner,
  ) async => (await db.query(
    TeacherProgrammeTables.chapitre,
    where: 'id = ? AND owner_uid = ? AND deleted_at IS NULL',
    whereArgs: [id, owner],
  )).firstOrNull;

  static Future<int> _next(
    DatabaseExecutor txn,
    String table,
    String column,
    String id,
  ) async =>
      (await txn.rawQuery(
            'SELECT COALESCE(MAX(ordre) + 1, 0) AS next FROM $table '
            'WHERE $column = ?',
            [id],
          )).single['next']!
          as int;

  static Map<String, Object?> _refused(String code, int nowMs) => {
    'sync_status': SyncState.syncError.dbValue,
    'sync_error_code': code,
    'updated_at': nowMs,
  };

  static List<String> _exemplaires(Map<String, Object?> row) => [
    for (final e in _maps(row['exemplaires_json'])) e['chapitreId']! as String,
  ];

  static Iterable<Map<String, Object?>> _maps(Object? raw) => raw is String
      ? (jsonDecode(raw) as List).whereType<Map<String, Object?>>()
      : const [];
}
