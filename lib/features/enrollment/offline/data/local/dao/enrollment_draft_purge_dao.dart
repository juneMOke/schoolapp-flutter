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

  /// R5 : abandonne le brouillon neuf ([enrollmentId], s'il est donné) et
  /// son élève provisoire. Rend `true` quand l'élève est effacé ; `false`
  /// quand il est gardé (photo, pièce, versement, autre inscription) — il
  /// reste alors un brouillon ordinaire, que le guichet retrouve en liste.
  Future<bool> discardAbandonedDraft({
    String? enrollmentId,
    required String studentId,
  }) => _db.transaction((txn) async {
    final student = await txn.rawQuery(
      '''
      SELECT s.id FROM students s
      WHERE s.id = ?
        AND s.sync_status = 'DRAFT'
        AND s.synced_at IS NULL
        AND ${_untouched('s.id')}
      ''',
      [studentId],
    );
    if (student.isEmpty) return false;
    if (enrollmentId != null) {
      final draft = await txn.query(
        'enrollments',
        columns: const ['id'],
        where: "id = ? AND sync_status = 'DRAFT' AND synced_at IS NULL",
        whereArgs: [enrollmentId],
      );
      if (draft.isNotEmpty) await _dropEnrollment(txn, enrollmentId);
    }
    return _dropStudentIfOrphan(txn, studentId);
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
