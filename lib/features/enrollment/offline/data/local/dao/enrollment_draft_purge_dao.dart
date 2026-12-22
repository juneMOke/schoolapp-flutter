import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/draft_student_files.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_draft_dao.dart';

export 'draft_student_files.dart' show DraftDiscardOutcome;
import 'package:sqflite_common/sqlite_api.dart';

/// Efface des brouillons d'inscription devenus sans objet :
/// - V5 (16/12) : ceux d'une année qui n'est plus l'année en cours, au
///   démarrage du module ;
/// - R5 : celui que l'assistant abandonne quand le guichet rattache la saisie
///   au dossier d'un élève désactivé qui revient.
///
/// Seul un brouillon **jamais synchronisé** est visé : une correction rouverte
/// (`reopenFinalizedDossier`) repasse en DRAFT mais garde son `synced_at`, et
/// le serveur la connaît — l'effacer ici, le pull ne la rendrait pas.
///
/// Prudence : un brouillon dont l'élève porte déjà une pièce jointe ou une
/// photo (fichiers et envois à part), un versement, ou une créance déjà
/// touchée par un versement, est **gardé** ; l'élève n'est effacé que s'il
/// n'est lui-même qu'un brouillon sans autre inscription. Les fiches tuteurs
/// (`parents`) restent : elles peuvent servir à une fratrie.
class EnrollmentDraftPurgeDao {
  final Database _db;

  const EnrollmentDraftPurgeDao(this._db);

  /// L'élève ne porte rien qu'on ne puisse perdre (alias `e` = l'inscription,
  /// ou `s` = l'élève, selon [column]).
  static String _untouched(String column) =>
      '''
      NOT EXISTS (SELECT 1 FROM student_documents d
                  WHERE d.student_id = $column)
      AND NOT EXISTS (SELECT 1 FROM student_photos p
                      WHERE p.student_id = $column)
      AND NOT EXISTS (SELECT 1 FROM payments pay
                      WHERE pay.student_id = $column)
      AND NOT EXISTS (SELECT 1 FROM student_charges c
                      WHERE c.student_id = $column
                        AND (c.amount_paid_in_cents <> 0
                             OR c.optimistic_paid_in_cents <> 0))''';

  /// Rend le nombre de brouillons effacés.
  Future<int> purgeDraftsOutsideYear(String currentAcademicYearId) =>
      _db.transaction((txn) async {
        final rows = await txn.rawQuery(
          '''
          SELECT e.id AS enrollment_id, e.student_id AS student_id
          FROM enrollments e
          WHERE e.sync_status = 'DRAFT'
            AND e.synced_at IS NULL
            AND e.academic_year_id <> ?
            AND ${_untouched('e.student_id')}
          ''',
          [currentAcademicYearId],
        );
        for (final row in rows) {
          await _dropEnrollment(txn, row['enrollment_id']! as String);
          await _dropStudentIfOrphan(txn, row['student_id']! as String);
        }
        return rows.length;
      });

  /// R5 / R8 : la saisie vient d'être rattachée au dossier de
  /// [attachedStudentId] ; l'élève provisoire [draftStudentId] (et son
  /// brouillon [enrollmentId], s'il est donné) part.
  ///
  /// Ses tuteurs passent au dossier rattaché quand celui-ci n'en a aucun
  /// (sinon le dossier garde les siens) ; sa photo et ses pièces partent
  /// avec leurs envois en file — le dossier garde les siennes. Un élève
  /// déjà synchronisé, ou qui porte un versement, n'est jamais effacé.
  Future<DraftDiscardOutcome> discardAttachedDraft({
    String? enrollmentId,
    required String draftStudentId,
    required String attachedStudentId,
  }) => _db.transaction((txn) async {
    final student = await txn.rawQuery(
      '''
      SELECT s.id FROM students s
      WHERE s.id = ?
        AND s.sync_status = 'DRAFT'
        AND s.synced_at IS NULL
        AND NOT EXISTS (SELECT 1 FROM payments pay
                        WHERE pay.student_id = s.id)
      ''',
      [draftStudentId],
    );
    if (student.isEmpty || draftStudentId == attachedStudentId) {
      return DraftDiscardOutcome.none;
    }
    if (enrollmentId != null) {
      final draft = await txn.query(
        'enrollments',
        columns: const ['id'],
        where:
            "id = ? AND student_id = ? AND sync_status = 'DRAFT' "
            'AND synced_at IS NULL',
        whereArgs: [enrollmentId, draftStudentId],
      );
      if (draft.isNotEmpty) await _dropEnrollment(txn, enrollmentId);
    }
    final others = await txn.query(
      'enrollments',
      columns: const ['id'],
      where: 'student_id = ?',
      whereArgs: [draftStudentId],
      limit: 1,
    );
    if (others.isNotEmpty) return DraftDiscardOutcome.none;
    final kept = await txn.query(
      'student_parent',
      columns: const ['parent_id'],
      where: 'student_id = ?',
      whereArgs: [attachedStudentId],
      limit: 1,
    );
    if (kept.isEmpty) {
      await txn.update(
        'student_parent',
        {'student_id': attachedStudentId},
        where: 'student_id = ?',
        whereArgs: [draftStudentId],
      );
    }
    final files = await DraftStudentFiles.drop(txn, draftStudentId);
    await _dropStudentIfOrphan(txn, draftStudentId);
    return files;
  });

  /// Liste R15 · assistant R18 : la secrétaire supprime un brouillon.
  ///
  /// Contrairement à la purge, le geste est voulu : la saisie part **avec ses
  /// pièces jointes et sa photo**, et leurs envois en file sont acquittés
  /// sur place (ils attendaient l'inscription, qui n'existera jamais). Seul un
  /// brouillon jamais synchronisé est visé ; un versement ou une créance
  /// touchée le retient (impossible pour un brouillon, gardé par prudence).
  /// Un élève qui a une autre inscription (réinscription) est gardé, avec
  /// ses pièces et sa photo : seule l'inscription part.
  Future<DraftDiscardOutcome> discardDraft(String enrollmentId) =>
      _db.transaction((txn) async {
        final rows = await txn.rawQuery(
          '''
          SELECT e.student_id AS student_id
          FROM enrollments e
          WHERE e.id = ?
            AND e.sync_status = 'DRAFT'
            AND e.synced_at IS NULL
            AND NOT EXISTS (SELECT 1 FROM payments pay
                            WHERE pay.student_id = e.student_id)
            AND NOT EXISTS (SELECT 1 FROM student_charges c
                            WHERE c.student_id = e.student_id
                              AND (c.amount_paid_in_cents <> 0
                                   OR c.optimistic_paid_in_cents <> 0))
          ''',
          [enrollmentId],
        );
        if (rows.isEmpty) return DraftDiscardOutcome.none;
        final studentId = rows.single['student_id']! as String;
        await _dropEnrollment(txn, enrollmentId);
        // Un dossier confirmé, refusé par le serveur puis rouvert (SYNC_ERROR
        // → DRAFT, jamais synchronisé) garde son entrée d'outbox en erreur et
        // sa fiche provisoire : elles partent avec lui.
        await OutboxDao(
          txn,
        ).markAcked(EnrollmentDraftDao.aggregateEntryId(enrollmentId));
        await txn.delete(
          'generated_documents',
          where: "enrollment_id = ? AND status = 'PROVISIONAL'",
          whereArgs: [enrollmentId],
        );
        final orphan = await txn.query(
          'enrollments',
          columns: const ['id'],
          where: 'student_id = ?',
          whereArgs: [studentId],
          limit: 1,
        );
        final draftStudent = await txn.query(
          'students',
          columns: const ['id'],
          where: "id = ? AND sync_status = 'DRAFT' AND synced_at IS NULL",
          whereArgs: [studentId],
        );
        if (orphan.isNotEmpty || draftStudent.isEmpty) {
          return const DraftDiscardOutcome(discarded: true);
        }
        final files = await DraftStudentFiles.drop(txn, studentId);
        await _dropStudentIfOrphan(txn, studentId);
        return files;
      });

  static Future<void> _dropEnrollment(Transaction txn, String id) async {
    await txn.delete(
      'enrollment_reductions',
      where: 'enrollment_id = ?',
      whereArgs: [id],
    );
    await txn.delete(
      'enrollments',
      where: "id = ? AND sync_status = 'DRAFT'",
      whereArgs: [id],
    );
  }

  static Future<bool> _dropStudentIfOrphan(
    Transaction txn,
    String studentId,
  ) async {
    final others = await txn.query(
      'enrollments',
      columns: const ['id'],
      where: 'student_id = ?',
      whereArgs: [studentId],
      limit: 1,
    );
    if (others.isNotEmpty) return false;
    final draftStudent = await txn.query(
      'students',
      columns: const ['id'],
      where: "id = ? AND sync_status = 'DRAFT'",
      whereArgs: [studentId],
    );
    if (draftStudent.isEmpty) return false;
    await txn.delete(
      'student_parent',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    await txn.delete(
      'student_charges',
      where: 'student_id = ?',
      whereArgs: [studentId],
    );
    await txn.delete('students', where: 'id = ?', whereArgs: [studentId]);
    return true;
  }
}
