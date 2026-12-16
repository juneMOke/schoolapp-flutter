import 'package:sqflite_common/sqlite_api.dart';

/// V5 (16/12) : un brouillon d'inscription d'une année qui n'est plus
/// l'année en cours n'a plus d'objet — on l'efface au démarrage du module.
///
/// Seul un brouillon **jamais synchronisé** est visé : une correction rouverte
/// (`reopenFinalizedDossier`) repasse en DRAFT mais garde son `synced_at`, et
/// le serveur la connaît — l'effacer ici, le pull ne la rendrait pas.
///
/// Prudence : un brouillon dont l'élève porte déjà une pièce jointe ou une
/// photo (fichiers et envois à part), ou une créance déjà touchée par un
/// versement, est **gardé** ; l'élève n'est effacé
/// que s'il n'est lui-même qu'un brouillon sans autre inscription. Les fiches
/// tuteurs (`parents`) restent : elles peuvent servir à une fratrie.
class EnrollmentDraftPurgeDao {
  final Database _db;

  const EnrollmentDraftPurgeDao(this._db);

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
            AND NOT EXISTS (SELECT 1 FROM payments pay
                            WHERE pay.student_id = e.student_id)
            AND NOT EXISTS (SELECT 1 FROM student_documents d
                            WHERE d.student_id = e.student_id)
            AND NOT EXISTS (SELECT 1 FROM student_photos p
                            WHERE p.student_id = e.student_id)
            AND NOT EXISTS (SELECT 1 FROM student_charges c
                            WHERE c.student_id = e.student_id
                              AND (c.amount_paid_in_cents <> 0
                                   OR c.optimistic_paid_in_cents <> 0))
          ''',
          [currentAcademicYearId],
        );
        for (final row in rows) {
          final enrollmentId = row['enrollment_id']! as String;
          final studentId = row['student_id']! as String;
          await txn.delete(
            'enrollment_reductions',
            where: 'enrollment_id = ?',
            whereArgs: [enrollmentId],
          );
          await txn.delete(
            'enrollments',
            where: "id = ? AND sync_status = 'DRAFT'",
            whereArgs: [enrollmentId],
          );
          final others = await txn.query(
            'enrollments',
            columns: const ['id'],
            where: 'student_id = ?',
            whereArgs: [studentId],
            limit: 1,
          );
          if (others.isNotEmpty) continue;
          final draftStudent = await txn.query(
            'students',
            columns: const ['id'],
            where: "id = ? AND sync_status = 'DRAFT'",
            whereArgs: [studentId],
          );
          if (draftStudent.isEmpty) continue;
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
        }
        return rows.length;
      });
}
