import 'dart:convert';

import 'package:school_app_flutter/core/helpers/epoch_iso_helper.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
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
    final lessons = _keepIds(
      draft.lessons,
      row?['lecons_json'],
      'titre',
      newId,
    );
    final periodChanged = await _periodChanged(txn, row, draft.periodId);
    final copies = {
      for (final e in _maps(row?['exemplaires_json']))
        e['coursId']: e['chapitreId']! as String,
    };
    final classChapters = {
      for (final c in coursIds)
        c: copies[c] ?? TeacherChapterOutbox.classChapterId(id, c),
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

    final previous = await _preparation(txn, id, owner);
    final goals = _keepIds(
      draft.goals,
      previous?['objectifs_json'],
      'texte',
      newId,
    );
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
        periodChanged: periodChanged,
        lessons: lessons,
        clientUpdatedAt: now,
      ).body,
      writer,
      nowMs,
    );
    if (previous == null && goals.isEmpty && draft.strategies.isEmpty) {
      return classChapters;
    }
    await _savePreparation(
      txn,
      id,
      goals: goals,
      strategies: draft.strategies,
      writer: writer,
      nowMs: nowMs,
    );
    return classChapters;
  });

  /// Enregistre les objectifs et les stratégies de [id] sans toucher au
  /// chapitre : un chapitre de l'école ne se modifie pas ici.
  Future<void> savePreparation(
    String id, {
    required List<String> goals,
    required List<String> strategies,
    required String Function() newId,
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final previous = await _preparation(txn, id, ownerKey(writer.uid));
    await _savePreparation(
      txn,
      id,
      goals: _keepIds(goals, previous?['objectifs_json'], 'texte', newId),
      strategies: strategies,
      writer: writer,
      nowMs: nowMs,
    );
  });

  static Future<void> _savePreparation(
    DatabaseExecutor txn,
    String id, {
    required List<Map<String, Object?>> goals,
    required List<String> strategies,
    required Writer writer,
    required int nowMs,
  }) async {
    final owner = ownerKey(writer.uid);
    final now = EpochIsoHelper.toIso(nowMs);
    await txn.insert(
      TeacherProgrammeTables.preparation,
      {
        'chapitre_id': id,
        'owner_uid': owner,
        'objectifs_json': jsonEncode(goals),
        'strategies_json': jsonEncode(strategies),
        'sync_status': SyncState.pendingSync.dbValue,
        'sync_error_code': null,
        'client_updated_at': now,
        'updated_at': nowMs,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final row = await _row(txn, id, owner);
    for (final e in row == null ? const <String>[] : _exemplaires(row)) {
      await _prepareExemplaire(txn, e, goals, strategies);
    }
    await _enqueue(
      txn,
      TeacherChapterOutbox.preparationEntry(id, writer.uid),
      TeacherChapterOutbox.preparationType,
      id,
      PreparationPayload(id, now, {
        'objectifs': goals,
        'strategies': strategies,
        'clientUpdatedAt': now,
      }).toJson(),
      writer,
      nowMs,
    );
  }

  /// Le chapitre de la classe montre tout de suite la préparation au journal,
  /// comme le serveur le fera ; un objectif gardé reste coché.
  static Future<void> _prepareExemplaire(
    DatabaseExecutor txn,
    String id,
    List<Map<String, Object?>> goals,
    List<String> strategies,
  ) async {
    final row = (await txn.query(
      ProgrammeTables.chapitre,
      columns: ['objectifs_json'],
      where: 'id = ?',
      whereArgs: [id],
    )).firstOrNull;
    if (row == null) return;
    final reached = {
      for (final g in _maps(row['objectifs_json']))
        if (g['atteint'] == true) g['id'],
    };
    await txn.update(
      ProgrammeTables.chapitre,
      {
        'objectifs_json': jsonEncode([
          for (final g in goals) {...g, 'atteint': reached.contains(g['id'])},
        ]),
        'strategies_json': jsonEncode(strategies),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Supprime un chapitre que le serveur connaît : masqué tout de suite, il
  /// part pour de bon à l'accusé. Son envoi en attente est remplacé.
  Future<void> delete(
    String id, {
    required Writer writer,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final updated = await txn.update(
      TeacherProgrammeTables.chapitre,
      {
        'deleted_at': EpochIsoHelper.toIso(nowMs),
        'sync_status': SyncState.pendingSync.dbValue,
        'sync_error_code': null,
        'updated_at': nowMs,
      },
      where: 'id = ? AND owner_uid = ? AND deleted_at IS NULL',
      whereArgs: [id, ownerKey(writer.uid)],
    );
    if (updated == 0) return;
    await OutboxGestures.discard(txn, [
      TeacherChapterOutbox.preparationEntry(id, writer.uid),
    ]);
    await _enqueue(
      txn,
      TeacherChapterOutbox.chapterEntry(id),
      TeacherChapterOutbox.chapterType,
      id,
      TeacherChapterPayload.deletion(id).toJson(),
      writer,
      nowMs,
    );
  });

  /// Le serveur refuse la suppression (une séance ou une évaluation s'est
  /// ajoutée) : le chapitre revient, avec le motif.
  Future<void> restoreDeleted(
    String id, {
    required String? uid,
    required String code,
    required int nowMs,
  }) => _db.update(
    TeacherProgrammeTables.chapitre,
    {'deleted_at': null, ..._refused(code, nowMs)},
    where: 'id = ? AND owner_uid = ? AND deleted_at IS NOT NULL',
    whereArgs: [id, ownerKey(uid)],
  );

  /// Ce qui a été saisi pour [id] ; nul, il n'est plus sur la tablette.
  Future<TeacherChapterDraft?> draftOf(
    String id, {
    required String? uid,
  }) async {
    final owner = ownerKey(uid);
    final row = await _row(_db, id, owner);
    if (row == null) return null;
    final prep = await _preparation(_db, id, owner);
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
  Future<void> discard(String id, {required String? uid}) =>
      _remove(id, uid, (row) => row['server_known'] == 0);

  /// La suppression est accusée : le chapitre et ses exemplaires partent.
  Future<void> applyDeletionAck(String id, {required String? uid}) =>
      _remove(id, uid, (row) => row['deleted_at'] != null);

  Future<void> _remove(
    String id,
    String? uid,
    bool Function(Map<String, Object?> row) when,
  ) async {
    final owner = ownerKey(uid);
    final files = await _db.transaction((txn) async {
      final row = (await txn.query(
        TeacherProgrammeTables.chapitre,
        where: 'id = ? AND owner_uid = ?',
        whereArgs: [id, owner],
      )).firstOrNull;
      if (row == null || !when(row)) return const <String>[];
      final ids = _exemplaires(row);
      for (final e in ids) {
        await PendingEvaluationChapitres.detach(txn, e);
      }
      final files = await ProgrammePurge.removeChapitres(txn, ids);
      await OutboxGestures.discard(txn, [
        TeacherChapterOutbox.chapterEntry(id),
        TeacherChapterOutbox.preparationEntry(id, uid),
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

  /// Une leçon ou un objectif qui garde son texte garde son id : une séance,
  /// un contenu ou une coche peut le citer. Un texte neuf à la place d'un
  /// texte disparu est le même élément, corrigé.
  static List<Map<String, Object?>> _keepIds(
    List<String> texts,
    Object? previous,
    String field,
    String Function() newId,
  ) {
    final known = <Map<String, Object?>?>[..._maps(previous)];
    final kept = List<Map<String, Object?>?>.filled(texts.length, null);
    for (final (i, text) in texts.indexed) {
      final at = known.indexWhere((k) => k != null && k[field] == text);
      if (at < 0) continue;
      kept[i] = known[at];
      known[at] = null;
    }
    return [
      for (final (i, text) in texts.indexed)
        kept[i] ??
            (i < known.length && known[i] != null
                ? {...known[i]!, field: text}
                : {'id': newId(), field: text}),
    ];
  }

  /// L'enseignant a-t-il changé la période depuis la version du serveur ? Un
  /// envoi en attente ou refusé qui la changeait la change toujours.
  static Future<bool> _periodChanged(
    DatabaseExecutor txn,
    Map<String, Object?>? row,
    String? periodId,
  ) async {
    if (row == null ||
        row['server_known'] == 0 ||
        row['sous_periode_id'] != periodId) {
      return true;
    }
    if (row['sync_status'] == SyncState.synced.dbValue) return false;
    final entry = (await txn.query(
      OutboxDao.table,
      columns: ['payload'],
      where: 'id = ?',
      whereArgs: [TeacherChapterOutbox.chapterEntry(row['id']! as String)],
    )).firstOrNull;
    final payload = entry == null
        ? null
        : TeacherChapterPayload.tryParse(
            jsonDecode(entry['payload']! as String),
          );
    return payload?.body['sousPeriodeModifiee'] != false;
  }

  static Future<Map<String, Object?>?> _preparation(
    DatabaseExecutor db,
    String id,
    String owner,
  ) async => (await db.query(
    TeacherProgrammeTables.preparation,
    where: 'chapitre_id = ? AND owner_uid = ?',
    whereArgs: [id, owner],
  )).firstOrNull;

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
