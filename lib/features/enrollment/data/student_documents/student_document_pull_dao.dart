import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_wire.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Descente du flux `student.documents` (pièces jointes v2) : les pièces du
/// serveur, toutes années, métadonnées seules — un ancien élève retrouve ses
/// pièces « Déjà au dossier ».
class StudentDocumentPullDao {
  final Database _db;

  const StudentDocumentPullDao(this._db);

  /// Applique une page du flux `student.documents`. Une pièce encore
  /// travaillée sur l'appareil (en attente, refusée, retrait en file) n'est
  /// jamais écrasée. Une pierre tombale efface la ligne : rend les ids
  /// effacés, dont l'appelant efface les octets.
  Future<({int upserted, List<String> erased})> applyPulled(
    List<PulledStudentDocument> items, {
    required String schoolId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    var upserted = 0;
    final erased = <String>[];
    for (final item in items) {
      final d = item.document;
      final rows = await txn.query(
        StudentDocumentDao.table,
        columns: ['sync_status'],
        where: 'id = ?',
        whereArgs: [d.id],
      );
      final local = rows.isEmpty ? null : rows.single['sync_status'];
      if (item.removed) {
        if (local != null) {
          await txn.delete(
            StudentDocumentDao.table,
            where: 'id = ?',
            whereArgs: [d.id],
          );
          await OutboxDao(
            txn,
          ).markAcked(StudentDocumentDao.uploadEntryId(d.id));
          erased.add(d.id);
        }
        continue;
      }
      if (local != null && local != StudentDocumentDao.synced) continue;
      final values = <String, Object?>{
        'id': d.id,
        'school_id': schoolId,
        'student_id': d.studentId,
        'academic_year_id': d.academicYearId,
        'kind': d.kind.wire,
        'school_level_id': d.level?.schoolLevelId,
        'level_key': d.level?.levelKey,
        'level_name': d.level?.levelName,
        'file_name': d.fileName,
        'mime_type': d.mimeType,
        'size_bytes': d.sizeBytes,
        'captured_at': d.capturedAt.toUtc().toIso8601String(),
        'sync_status': StudentDocumentDao.synced,
        'updated_at': nowMs,
        // L'auteur ne s'efface pas sur un silence (serveur d'avant le champ).
        if (item.createdBy case final by?) ...{
          'created_by_id': by.id,
          'created_by_name': by.name,
        },
      };
      if (local == null) {
        await txn.insert(StudentDocumentDao.table, values);
      } else {
        await txn.update(
          StudentDocumentDao.table,
          values,
          where: 'id = ?',
          whereArgs: [d.id],
        );
      }
      upserted++;
    }
    return (upserted: upserted, erased: erased);
  });
}
