import 'dart:convert';

import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/outbox_gesture.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/class_journal/data/sync/journal_review_dto.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_review.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les gestes de l'enseignant sur le suivi de son journal.
enum JournalReviewGesture {
  reply('JOURNAL_REPONSE'),
  read('JOURNAL_LECTURE');

  const JournalReviewGesture(this.type);
  final String type;

  String entry(String id, String? uid) => '$type:$id:${uid ?? ''}';
}

/// `journal_suivi` : ce qui descend, ce qui se lit, et les deux gestes.
class JournalReviewDao {
  static const table = 'journal_suivi';

  final Database _db;

  const JournalReviewDao(this._db);

  Future<int> apply(
    List<JournalReviewDto> items, {
    required String? ownerUid,
    required int nowMs,
  }) => _db.transaction((txn) async {
    for (final item in items) {
      await _put(txn, item, ownerKey(ownerUid), nowMs);
    }
    return items.length;
  });

  /// Une remarque ouverte ici reste lue tant que le serveur l'ignore.
  static Future<void> _put(
    DatabaseExecutor db,
    JournalReviewDto item,
    String owner,
    int nowMs,
  ) async {
    final known = await db.query(
      table,
      columns: ['lu_le'],
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [item.id, owner],
    );
    await db.insert(table, {
      ...item.columns,
      'id': item.id,
      'owner_uid': owner,
      'lu_le': item.columns['lu_le'] ?? known.firstOrNull?['lu_le'],
      'sync_status': SyncState.synced.dbValue,
      'updated_at': nowMs,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<JournalReview> read(String? uid) async {
    final rows = await _db.query(
      table,
      where: 'owner_uid = ? AND actif = 1',
      whereArgs: [ownerKey(uid)],
      orderBy: 'fait_le, id',
    );
    Iterable<Map<String, Object?>> of(String type) =>
        rows.where((r) => r['type'] == type);
    final replies = <Object?, List<ReviewReply>>{};
    for (final r in of('REPONSE')) {
      (replies[r['parent_id']] ??= []).add(
        ReviewReply(
          id: r['id']! as String,
          text: r.text('texte') ?? '',
          at: _instant(r),
          syncState: RecordSyncState.fromDb(r['sync_status'] as String?),
        ),
      );
    }
    return JournalReview(
      visas: {
        for (final r in of('VISA'))
          _day(r): (by: r.text('auteur'), at: _instant(r)),
      },
      remarks: [
        for (final r in of('REMARQUE'))
          ReviewRemark(
            id: r['id']! as String,
            day: _day(r),
            coursId: r.text('cours_id'),
            timeSlotId: r.text('time_slot_id'),
            text: r.text('texte') ?? '',
            by: r.text('auteur'),
            at: _instant(r),
            read: r['lu_le'] != null,
            replies: replies[r['id']] ?? const [],
          ),
      ],
      reminders: [
        for (final r in of('RELANCE').toList().reversed)
          ReviewReminder(
            id: r['id']! as String,
            text: r.text('texte') ?? '',
            by: r.text('auteur'),
            at: _instant(r),
            sessions: await _sessions(r['seances_json']),
          ),
      ],
    );
  }

  static DateTime _day(Map<String, Object?> row) =>
      DateTime.parse(row['jour']! as String);

  static DateTime _instant(Map<String, Object?> row) =>
      DateTime.parse(row['fait_le']! as String);

  Future<List<RemindedSession>> _sessions(Object? json) async {
    final raw = json is String ? jsonDecode(json) : null;
    if (raw is! List) return const [];
    final out = <RemindedSession>[];
    for (final item in raw.whereType<Map<dynamic, dynamic>>()) {
      final cours = item.text('coursId');
      final slot = item.text('timeSlotId');
      final day = item.day('date');
      if (cours == null || slot == null || day == null) continue;
      final written = (await _db.query(
        'journal_seance',
        columns: ['objectif', 'contenu', 'evaluation'],
        where: 'cours_id = ? AND date_seance = ? AND time_slot_id = ?',
        whereArgs: [cours, day, slot],
      )).firstOrNull;
      out.add(
        RemindedSession(
          coursId: cours,
          timeSlotId: slot,
          day: DateTime.parse(day),
          fields: JournalFields(
            objectif: written?.text('objectif') ?? '',
            contenu: written?.text('contenu') ?? '',
            evaluation: written?.text('evaluation') ?? '',
          ),
        ),
      );
    }
    return out;
  }

  /// Range une réponse et la met en file. Répondre, c'est avoir lu. La même
  /// réponse rangée deux fois ne part qu'une fois.
  Future<void> reply(
    String remarkId, {
    required String id,
    required String text,
    required String? uid,
    required String? schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final owner = ownerKey(uid);
    final at = _iso(nowMs);
    final remark = (await txn.query(
      table,
      where: 'id = ? AND owner_uid = ?',
      whereArgs: [remarkId, owner],
    )).single;
    await txn.insert(table, {
      'id': id,
      'owner_uid': owner,
      'type': 'REPONSE',
      for (final c in const ['jour', 'cours_id', 'time_slot_id']) c: remark[c],
      'parent_id': remarkId,
      'texte': text,
      'fait_le': at,
      'sync_status': SyncState.pendingSync.dbValue,
      'updated_at': nowMs,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    await _setRead(txn, remarkId, owner, nowMs);
    await enqueueOutboxGesture(
      txn,
      entryId: JournalReviewGesture.reply.entry(id, uid),
      type: JournalReviewGesture.reply.type,
      aggregateId: remarkId,
      payload: {
        'id': id,
        'remarqueId': remarkId,
        'texte': text,
        'clientCreatedAt': at,
      },
      schoolId: schoolId,
      nowMs: nowMs,
      authorId: uid,
    );
  });

  /// Ouvrir une remarque vaut lecture ; la première compte.
  Future<void> markRead(
    List<String> remarkIds, {
    required String? uid,
    required String? schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    for (final id in remarkIds) {
      if (await _setRead(txn, id, ownerKey(uid), nowMs) == 0) continue;
      await enqueueOutboxGesture(
        txn,
        entryId: JournalReviewGesture.read.entry(id, uid),
        type: JournalReviewGesture.read.type,
        aggregateId: id,
        payload: {'remarqueId': id, 'lueLe': _iso(nowMs)},
        schoolId: schoolId,
        nowMs: nowMs,
        authorId: uid,
      );
    }
  });

  static Future<int> _setRead(
    DatabaseExecutor db,
    String id,
    String owner,
    int nowMs,
  ) => db.update(
    table,
    {'lu_le': _iso(nowMs)},
    where: 'id = ? AND owner_uid = ? AND lu_le IS NULL',
    whereArgs: [id, owner],
  );

  /// L'accusé d'une réponse : la ligne du serveur remplace la nôtre.
  Future<void> applyReplyAck(
    String id,
    JournalReviewDto? kept, {
    required String? uid,
    required int nowMs,
  }) => kept == null
      ? _setSync(id, uid, SyncState.synced)
      : apply([kept], ownerUid: uid, nowMs: nowMs);

  Future<void> markReplyRejected(String id, String? uid) =>
      _setSync(id, uid, SyncState.syncError);

  Future<void> _setSync(String id, String? uid, SyncState state) => _db.update(
    table,
    {'sync_status': state.dbValue},
    where: 'id = ? AND owner_uid = ?',
    whereArgs: [id, ownerKey(uid)],
  );

  static String _iso(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toIso8601String();
}
