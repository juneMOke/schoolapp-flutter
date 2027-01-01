import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';

/// Écriture et lecture locales de la réinscription par classe (R23).
///
/// Un lot = une entrée d'outbox (au plus [maxLines] lignes, contrat) + ses
/// lignes dans `reenrollment_batch_lines`, dans la même transaction. Le
/// serveur tranche ligne par ligne ; une réponse 200 solde l'entrée.
class ReenrollmentBatchDao {
  static const String table = 'reenrollment_batch_lines';
  static const String aggregateType = 'REENROLLMENT_BATCH';

  /// Le contrat admet 100 lignes, mais le serveur scelle une attestation
  /// par ligne (~210 ms) : 40 lignes tiennent en ~8 s, sous le délai de la
  /// requête, et un échec réseau ne fait rejouer qu'un petit lot.
  static const int maxLines = 40;

  final Database _db;

  const ReenrollmentBatchDao(this._db);

  static String entryId(String batchId) => '$aggregateType:$batchId';

  /// Enregistre [lines] en lots de [maxLines], une entrée d'outbox chacun.
  /// Une ligne dont l'élève est déjà réinscrit ou en attente est ignorée :
  /// un double appui n'envoie rien de plus. Rend les lignes retenues.
  Future<List<ReenrollmentBatchLine>> enqueue(
    List<ReenrollmentBatchLine> lines, {
    required String Function() newBatchId,
    required String targetAcademicYearId,
    required String schoolId,
    required String? authorId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    // Une seule heure de guichet pour tout le lot : celle de sa confirmation.
    final recordedAt = DateTime.fromMillisecondsSinceEpoch(
      nowMs,
      isUtc: true,
    ).toIso8601String();
    final kept = <ReenrollmentBatchLine>[];
    for (final line in lines) {
      final existing = await txn.query(
        table,
        columns: ['status'],
        where: 'enrollment_id = ?',
        whereArgs: [line.enrollmentId],
        limit: 1,
      );
      final status = existing.isEmpty
          ? null
          : ReenrollmentBatchStatus.fromWire(
              existing.single['status'] as String?,
            );
      // Une ligne refusée se renvoie (l'agent a corrigé), les autres non.
      if (status != null && status != ReenrollmentBatchStatus.rejected) {
        continue;
      }
      kept.add(line);
    }
    for (var start = 0; start < kept.length; start += maxLines) {
      final chunk = kept.sublist(
        start,
        (start + maxLines).clamp(0, kept.length),
      );
      final batchId = newBatchId();
      for (final line in chunk) {
        await txn.insert(table, {
          'enrollment_id': line.enrollmentId,
          'batch_id': batchId,
          'school_id': schoolId,
          'student_id': line.studentId,
          'academic_year_id': line.academicYearId,
          'school_level_group_id': line.schoolLevelGroupId,
          'school_level_id': line.schoolLevelId,
          'enrollment_date': line.enrollmentDate,
          'status': ReenrollmentBatchStatus.pending.wire,
          'code': null,
          'existing_enrollment_id': null,
          'created_at': nowMs,
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      }
      await OutboxDao(txn).enqueue(
        OutboxEntry(
          id: entryId(batchId),
          aggregateType: aggregateType,
          aggregateId: batchId,
          operation: OutboxOperation.create,
          payload: jsonEncode({
            'batchId': batchId,
            'targetAcademicYearId': targetAcademicYearId,
            'authorId': ?authorId,
            'lines': [for (final l in chunk) l.toWire(recordedAt: recordedAt)],
          }),
          schoolId: schoolId,
          createdAt: nowMs,
        ),
      );
    }
    return kept;
  });

  /// Applique les résultats du serveur, ligne par ligne ; une ligne du lot
  /// [batchId] que la réponse ne tranche pas passe refusée (`NO_RESULT`) :
  /// l'entrée est soldée, la ligne ne doit pas rester en attente.
  Future<void> applyResults(
    List<ReenrollmentBatchResult> results, {
    String? batchId,
  }) => _db.transaction((txn) async {
    for (final r in results) {
      await txn.update(
        table,
        {
          'status': r.status.wire,
          'code': r.code,
          'existing_enrollment_id': r.existingEnrollmentId,
        },
        where: 'enrollment_id = ?',
        whereArgs: [r.enrollmentId],
      );
    }
    if (batchId != null) {
      await txn.update(
        table,
        {'status': ReenrollmentBatchStatus.rejected.wire, 'code': 'NO_RESULT'},
        where: 'batch_id = ? AND status = ?',
        whereArgs: [batchId, ReenrollmentBatchStatus.pending.wire],
      );
    }
  });

  /// Refus du lot ENTIER (4xx déterministe) : chaque ligne encore en
  /// attente est marquée refusée avec [code], pour ne pas rester « en
  /// attente » à jamais et pouvoir être renvoyée.
  Future<void> rejectBatch(String batchId, String code) => _db.update(
    table,
    {'status': ReenrollmentBatchStatus.rejected.wire, 'code': code},
    where: 'batch_id = ? AND status = ?',
    whereArgs: [batchId, ReenrollmentBatchStatus.pending.wire],
  );

  /// Lignes de lot des élèves [studentIds] pour l'année [academicYearId] :
  /// la superposition de la liste Réinscriptions.
  Future<Map<String, ReenrollmentBatchLine>> linesOfStudents(
    Iterable<String> studentIds, {
    required String academicYearId,
  }) async {
    final ids = studentIds.toList();
    if (ids.isEmpty) return const {};
    final placeholders = List.filled(ids.length, '?').join(', ');
    final rows = await _db.rawQuery(
      'SELECT * FROM $table WHERE academic_year_id = ? '
      'AND student_id IN ($placeholders)',
      [academicYearId, ...ids],
    );
    return {
      for (final r in rows)
        r['student_id'] as String: ReenrollmentBatchLine(
          enrollmentId: r['enrollment_id'] as String,
          studentId: r['student_id'] as String,
          academicYearId: r['academic_year_id'] as String,
          schoolLevelGroupId: r['school_level_group_id'] as String,
          schoolLevelId: r['school_level_id'] as String,
          enrollmentDate: r['enrollment_date'] as String,
          status: ReenrollmentBatchStatus.fromWire(r['status'] as String?),
          code: r['code'] as String?,
        ),
    };
  }
}
