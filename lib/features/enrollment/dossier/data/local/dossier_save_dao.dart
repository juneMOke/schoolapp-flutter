import 'dart:convert';

import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/guardian_replacement.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Le dossier ne s'enregistre pas sur place : introuvable, encore brouillon
/// ou annulé. Levée avant toute écriture.
class DossierNotEditableException implements Exception {
  final String enrollmentId;
  const DossierNotEditableException(this.enrollmentId);

  @override
  String toString() => 'DossierNotEditableException($enrollmentId)';
}

/// L'enregistrement d'un dossier confirmé, **sur place** (Dossier v2, R5/R6).
///
/// À l'inverse de la réédition v1 (`reopenFinalizedDossier`), l'inscription
/// ne repasse jamais en brouillon : son `status` ne bouge pas, la liste ne la
/// voit jamais en DRAFT. Une seule transaction écrit les colonnes, les
/// tuteurs, l'état `PENDING_SYNC` et l'entrée d'outbox `outbox-enr-<id>`
/// (REPLACE : deux enregistrements hors ligne partent en un push, F2).
class DossierSaveDao {
  final Database _db;

  const DossierSaveDao(this._db);

  /// Id déterministe de l'entrée d'outbox de l'agrégat, partagé avec la
  /// confirmation du brouillon.
  static String outboxEntryId(String enrollmentId) =>
      EnrollmentDraftDao.aggregateEntryId(enrollmentId);

  /// [studentColumns] / [enrollmentColumns] : les colonnes des sections
  /// ouvertes, déjà normalisées. [guardians] `null` = tuteurs non touchés.
  /// [sections] : les codes du journal (`IDENTITY`…) gardés dans
  /// `dossier_pending_sections` jusqu'à l'accusé — seulement si
  /// l'inscription a déjà été accusée une fois (`synced_at`).
  ///
  /// Lève [DossierNotEditableException], et, sur les tuteurs,
  /// `ParentPhoneConflictException`, `GuardianInputContradictionException`,
  /// `AmbiguousEmergencyContactException` : la transaction est alors
  /// annulée, rien n'est écrit.
  Future<void> save({
    required String enrollmentId,
    required Set<String> sections,
    Map<String, Object?> studentColumns = const {},
    Map<String, Object?> enrollmentColumns = const {},
    List<ParentDraft>? guardians,
    required int nowMs,
    String? schoolId,
    String? authorId,
  }) => _db.transaction((txn) async {
    final before = await _enrollmentRow(txn, enrollmentId);
    if (before == null ||
        before['sync_status'] == SyncState.draft.dbValue ||
        before['status'] == 'CANCELLED') {
      throw DossierNotEditableException(enrollmentId);
    }
    final studentId = before['student_id']! as String;
    final pending = SyncState.pendingSync.dbValue;
    final stamp = await _stampIn(txn, enrollmentId, nowMs);
    // Jamais accusé (confirmation encore en file) : le serveur n'écrira que
    // CONFIRMED, aucune ligne « Dossier modifié » ne viendra la remplacer.
    final acknowledged = before['synced_at'] != null;

    await txn.update(
      'students',
      {...studentColumns, 'sync_status': pending, 'updated_at': nowMs},
      where: 'id = ?',
      whereArgs: [studentId],
    );
    await txn.update(
      'enrollments',
      {
        ...enrollmentColumns,
        'sync_status': pending,
        // Un nouvel enregistrement corrige ce qu'un refus reprochait.
        'sync_error': null,
        'updated_at': nowMs,
        if (acknowledged) ...{
          'dossier_pending_sections': _union(
            before['dossier_pending_sections'] as String?,
            sections,
          ),
          // Date l'entrée en attente ; un refus déplace `updated_at`, pas elle.
          'dossier_saved_at': stamp,
        },
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
    if (guardians != null) {
      await replaceStudentGuardiansIn(
        txn,
        studentId,
        guardians,
        enforcePhoneUniqueness: true,
      );
    }

    final parents = await aggregateParentsIn(txn, studentId);
    final enrollment = EnrollmentLocalModel.fromMap(
      (await _enrollmentRow(txn, enrollmentId))!,
    );
    final studentRows = await txn.query(
      'students',
      where: 'id = ?',
      whereArgs: [studentId],
      limit: 1,
    );
    await enqueueEnrollmentAggregate(
      txn,
      enrollment: enrollment,
      student: StudentLocalModel.fromMap(studentRows.single),
      parents: parents,
      emitDocument: enrollment.emitDocument,
      outboxEntryId: outboxEntryId(enrollmentId),
      nowMs: stamp,
      schoolId: schoolId,
      authorId: authorId,
    );
  });

  /// L'horodatage de la nouvelle entrée, **strictement** après celui de
  /// l'entrée qu'elle remplace : c'est lui qui dit à l'accusé d'un envoi en
  /// vol qu'un enregistrement plus récent attend (garde de course).
  static Future<int> _stampIn(
    DatabaseExecutor txn,
    String enrollmentId,
    int nowMs,
  ) async {
    final rows = await txn.query(
      OutboxDao.table,
      columns: ['created_at'],
      where: 'id = ?',
      whereArgs: [outboxEntryId(enrollmentId)],
      limit: 1,
    );
    final previous = rows.isEmpty ? null : rows.single['created_at'] as int?;
    return previous != null && previous >= nowMs ? previous + 1 : nowMs;
  }

  static Future<Map<String, Object?>?> _enrollmentRow(
    DatabaseExecutor txn,
    String enrollmentId,
  ) async {
    final rows = await txn.query(
      'enrollments',
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  /// Les sections déjà en attente, plus [added] : le serveur verra un seul
  /// écart pour plusieurs enregistrements regroupés (F2).
  static String _union(String? stored, Set<String> added) {
    final known = <String>{...decodeSections(stored), ...added};
    return jsonEncode(known.toList());
  }

  /// Relit `dossier_pending_sections` (tableau JSON de codes) ; illisible
  /// ou absent : vide.
  static List<String> decodeSections(String? stored) {
    if (stored == null || stored.isEmpty) return const [];
    try {
      final raw = jsonDecode(stored);
      return raw is List
          ? [
              for (final s in raw)
                if (s is String) s,
            ]
          : const [];
    } on FormatException {
      return const [];
    }
  }
}
