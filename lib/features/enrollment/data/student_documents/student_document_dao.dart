import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_wire.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce qui part avec une pièce : ses métadonnées, sans les octets (relus dans
/// le magasin chiffré au moment de l'envoi).
class StudentDocumentUpload {
  final String id;
  final String studentId;
  final String? academicYearId;
  final StudentDocumentKind kind;

  /// La classe d'un bulletin (obligatoire pour un bulletin, v2).
  final ReportCardLevel? level;
  final String? fileName;
  final String mimeType;
  final int sizeBytes;
  final String? sha256;
  final String capturedAt;
  final String? authorId;

  const StudentDocumentUpload({
    required this.id,
    required this.studentId,
    required this.academicYearId,
    required this.kind,
    this.level,
    required this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
    required this.capturedAt,
    this.authorId,
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'studentId': studentId,
    'academicYearId': academicYearId,
    'kind': kind.wire,
    'schoolLevelId': level?.schoolLevelId,
    'levelKey': level?.levelKey,
    'levelName': level?.levelName,
    'fileName': fileName,
    'mimeType': mimeType,
    'sizeBytes': sizeBytes,
    'sha256': sha256,
    'capturedAt': capturedAt,
    'authorId': authorId,
  };

  static StudentDocumentUpload? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = raw['id'] as String?;
    final studentId = raw['studentId'] as String?;
    final mime = raw['mimeType'] as String?;
    if (id == null || studentId == null || mime == null) return null;
    return StudentDocumentUpload(
      id: id,
      studentId: studentId,
      academicYearId: raw['academicYearId'] as String?,
      kind: StudentDocumentKind.fromWire(raw['kind'] as String?),
      level: reportCardLevelOf(
        raw['schoolLevelId'],
        raw['levelKey'],
        raw['levelName'],
      ),
      fileName: raw['fileName'] as String?,
      mimeType: mime,
      sizeBytes: (raw['sizeBytes'] as num?)?.toInt() ?? 0,
      sha256: raw['sha256'] as String?,
      capturedAt: raw['capturedAt'] as String? ?? '',
      authorId: raw['authorId'] as String?,
    );
  }
}

/// Pièces jointes du dossier (R10) — **toujours avec leur entrée d'outbox,
/// dans la même transaction**. Les octets, eux, sont déjà scellés dans le
/// magasin : la ligne ne naît que si la pièce existe.
class StudentDocumentDao {
  static const String table = 'student_documents';
  static const String uploadType = 'STUDENT_DOCUMENT';
  static const String deleteType = 'STUDENT_DOCUMENT_DELETE';

  static const String pending = 'PENDING_SYNC';
  static const String synced = 'SYNCED';
  static const String refused = 'SYNC_ERROR';
  static const String deletePending = 'DELETE_PENDING';

  final Database _db;

  const StudentDocumentDao(this._db);

  static String uploadEntryId(String id) => '$uploadType:$id';
  static String deleteEntryId(String id) => '$deleteType:$id';

  /// Pièces visibles de [studentId] (un retrait en attente ne se montre
  /// plus), les plus récentes en tête.
  Future<List<StudentDocument>> live(String studentId) async {
    final rows = await _db.query(
      table,
      where: 'student_id = ? AND sync_status != ?',
      whereArgs: [studentId, deletePending],
      orderBy: 'captured_at DESC',
    );
    return rows.map(_entity).toList();
  }

  Future<Map<String, Object?>?> find(String id) async {
    final rows = await _db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  /// Écrit la pièce et son envoi. Pour un type unique (acte de naissance),
  /// l'ancienne pièce vivante quitte la liste : le serveur la remplace à
  /// réception de la nouvelle. Rend les ids retirés (leurs octets sont à
  /// effacer par l'appelant).
  Future<List<String>> add(
    StudentDocumentUpload upload, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final replaced = <String>[];
    if (upload.kind.single) {
      final previous = await txn.query(
        table,
        columns: ['id'],
        where: 'student_id = ? AND kind = ? AND sync_status != ?',
        whereArgs: [upload.studentId, upload.kind.wire, deletePending],
      );
      for (final row in previous) {
        final id = row['id']! as String;
        await txn.delete(table, where: 'id = ?', whereArgs: [id]);
        await OutboxDao(txn).markAcked(uploadEntryId(id));
        replaced.add(id);
      }
    }
    await txn.insert(table, {
      'id': upload.id,
      'school_id': schoolId,
      'student_id': upload.studentId,
      'academic_year_id': upload.academicYearId,
      'kind': upload.kind.wire,
      'school_level_id': upload.level?.schoolLevelId,
      'level_key': upload.level?.levelKey,
      'level_name': upload.level?.levelName,
      'file_name': upload.fileName,
      'mime_type': upload.mimeType,
      'size_bytes': upload.sizeBytes,
      'sha256': upload.sha256,
      'captured_at': upload.capturedAt,
      'sync_status': pending,
      'updated_at': nowMs,
    });
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: uploadEntryId(upload.id),
        aggregateType: uploadType,
        aggregateId: upload.studentId,
        operation: OutboxOperation.create,
        payload: jsonEncode(upload.toJson()),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
    return replaced;
  });

  /// Retire une pièce. Jamais partie (en attente ou refusée) : elle s'efface
  /// sur place, son envoi avec elle — rend `true`, ses octets sont à effacer.
  /// Déjà au serveur : retrait mis en file, la ligne disparaît de la liste.
  Future<bool> remove(
    String id, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final rows = await txn.query(table, where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return false;
    final row = rows.single;
    if (row['sync_status'] != synced) {
      await txn.delete(table, where: 'id = ?', whereArgs: [id]);
      await OutboxDao(txn).markAcked(uploadEntryId(id));
      return true;
    }
    await txn.update(
      table,
      {'sync_status': deletePending, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [id],
    );
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: deleteEntryId(id),
        aggregateType: deleteType,
        aggregateId: row['student_id']! as String,
        operation: OutboxOperation.update,
        payload: jsonEncode({'id': id, 'studentId': row['student_id']}),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
    return false;
  });

  Future<void> markSynced(String id, {required int nowMs}) => _db.update(
    table,
    {
      'sync_status': synced,
      'sync_error': null,
      'sync_error_code': null,
      'updated_at': nowMs,
    },
    where: 'id = ? AND sync_status = ?',
    whereArgs: [id, pending],
  );

  Future<void> markRefused(
    String id, {
    required String? code,
    required String reason,
    required int nowMs,
  }) => _db.update(
    table,
    {
      'sync_status': refused,
      'sync_error': reason,
      'sync_error_code': code,
      'updated_at': nowMs,
    },
    where: 'id = ?',
    whereArgs: [id],
  );

  /// Retrait refusé pour de bon par le serveur : la pièce y est toujours.
  /// Elle redevient visible, avec la raison, plutôt que de disparaître de
  /// l'écran seulement.
  Future<void> restoreAfterRefusedDelete(
    String id, {
    required String? code,
    required String reason,
    required int nowMs,
  }) => _db.update(
    table,
    {
      'sync_status': synced,
      'sync_error': reason,
      'sync_error_code': code,
      'updated_at': nowMs,
    },
    where: 'id = ? AND sync_status = ?',
    whereArgs: [id, deletePending],
  );

  /// Le retrait est accusé : la ligne s'efface.
  Future<void> forget(String id) =>
      _db.delete(table, where: 'id = ?', whereArgs: [id]);

  static StudentDocument _entity(Map<String, Object?> r) => StudentDocument(
    id: r['id']! as String,
    studentId: r['student_id']! as String,
    academicYearId: r['academic_year_id'] as String?,
    kind: StudentDocumentKind.fromWire(r['kind'] as String?),
    level: reportCardLevelOf(
      r['school_level_id'],
      r['level_key'],
      r['level_name'],
    ),
    fileName: r['file_name'] as String?,
    mimeType: r['mime_type']! as String,
    sizeBytes: r['size_bytes'] as int? ?? 0,
    capturedAt:
        DateTime.tryParse(r['captured_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    state: switch (r['sync_status']) {
      synced => StudentDocumentState.synced,
      refused => StudentDocumentState.refused,
      _ => StudentDocumentState.pending,
    },
    refusalCode: r['sync_error_code'] as String?,
  );
}
