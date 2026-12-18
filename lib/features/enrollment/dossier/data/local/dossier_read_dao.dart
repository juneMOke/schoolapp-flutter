import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/data/student_documents/student_document_dao.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que le dossier v2 lit en plus du détail v1 (`EnrollmentReadDao`) :
/// colonnes v203 de l'inscription, désactivations, photo, pièces avec leur
/// auteur, frais d'inscription reçus. Lignes brutes : l'assemblage vit dans
/// `DossierAssembler`.
class DossierReadDao {
  final Database _db;

  const DossierReadDao(this._db);

  /// Les colonnes de l'inscription propres au dossier v2, `null` si absente.
  Future<Map<String, Object?>?> enrollmentExtras(String enrollmentId) async {
    final rows = await _db.query(
      'enrollments',
      columns: [
        'first_schooling',
        'confirmed_by_id',
        'confirmed_by_name',
        'recorded_at',
        'enrollment_date',
        'dossier_pending_sections',
        'dossier_saved_at',
        'sync_status',
        'sync_error',
        'updated_at',
      ],
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  /// Toutes les périodes de désactivation de l'inscription (ouverte et
  /// fermées), la plus récente d'abord.
  Future<List<Map<String, Object?>>> suspensions(String enrollmentId) =>
      _db.query(
        'enrollment_suspensions',
        where: 'enrollment_id = ?',
        whereArgs: [enrollmentId],
        orderBy: 'suspended_at DESC',
      );

  Future<Map<String, Object?>?> photo(String studentId) async {
    final rows = await _db.query(
      'student_photos',
      where: 'student_id = ?',
      whereArgs: [studentId],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.single;
  }

  /// Les pièces visibles de l'élève, avec leur auteur (un retrait en file ne
  /// se montre plus).
  Future<List<Map<String, Object?>>> documents(String studentId) => _db.query(
    StudentDocumentDao.table,
    columns: [
      'id',
      'kind',
      'captured_at',
      'sync_status',
      'created_by_id',
      'created_by_name',
    ],
    where: 'student_id = ? AND sync_status != ?',
    whereArgs: [studentId, StudentDocumentDao.deletePending],
  );

  /// Les versements **en vigueur** de l'élève qui touchent un frais
  /// d'inscription (natures d'`EnrollmentFeeSummary`), pour l'année
  /// [academicYearId] : un montant par (versement, devise). Les devises ne
  /// s'additionnent jamais.
  Future<List<Map<String, Object?>>> registrationFeePayments({
    required String studentId,
    required String academicYearId,
  }) {
    final codes = EnrollmentFeeSummary.enrollmentFeeCodes.toList();
    final marks = List.filled(codes.length, '?').join(', ');
    return _db.rawQuery(
      'SELECT p.id AS payment_id, p.paid_at AS paid_at, '
      'p.collected_by_id AS author_id, p.collected_by_name AS author_name, '
      'p.sync_status AS sync_status, pa.currency AS currency, '
      'SUM(pa.amount_in_cents) AS amount '
      'FROM payments p JOIN payment_allocations pa ON pa.payment_id = p.id '
      'WHERE p.student_id = ? '
      'AND (p.academic_year_id IS NULL OR p.academic_year_id = ?) '
      'AND UPPER(TRIM(pa.fee_code)) IN ($marks) '
      'AND ${PaymentInForceSql.inForce('p')} '
      'GROUP BY p.id, pa.currency '
      'ORDER BY p.paid_at DESC',
      [studentId, academicYearId, ...codes],
    );
  }

  /// Le dossier est-il en attente d'un envoi de cette tablette ?
  static bool isPending(Object? syncStatus) =>
      syncStatus == SyncState.pendingSync.dbValue;
}
