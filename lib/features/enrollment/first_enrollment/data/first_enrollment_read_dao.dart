import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/year_fees.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_read_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/draft_stage.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/repositories/enrollment_pull_repository_impl.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lecture locale de la liste Première inscription (contrat §1) : toutes les
/// inscriptions de l'année, brouillons compris, avec ce que l'écran affiche,
/// filtre et trie. Le périmètre R1, les listes et les critères se jugent
/// ensuite en mémoire (au plus 1 500 lignes).
class FirstEnrollmentReadDao {
  final Database _db;

  const FirstEnrollmentReadDao(this._db);

  /// Ni annulées, ni simples pré-inscriptions : les confirmées et les
  /// brouillons de l'année.
  static const String _rowsSql = '''
    SELECT e.id AS enrollment_id, e.student_id AS student_id,
           e.enrollment_type AS enrollment_type,
           e.enrollment_date AS enrollment_date, e.recorded_at AS recorded_at,
           e.sync_status AS sync_status, e.status AS status,
           e.annual_matriculation_number AS annual_matricule,
           e.draft_stage AS draft_stage,
           e.draft_started_at AS draft_started_at,
           e.school_level_id AS level_id, sl.name AS level_name,
           sl.display_order AS level_order,
           e.school_level_group_id AS cycle_id, slg.name AS cycle_name,
           slg.display_order AS cycle_order,
           s.first_name AS first_name, s.last_name AS last_name,
           s.surname AS surname, s.gender AS gender,
           s.date_of_birth AS date_of_birth,
           s.matriculation_number AS classic_matricule,
           s.municipality AS municipality, s.neighborhood AS neighborhood,
           e.previous_school_name AS previous_school_name,
           e.previous_academic_year AS previous_academic_year,
           e.previous_school_level_group AS previous_school_level_group,
           e.previous_school_level AS previous_school_level,
           e.previous_school_level_id AS previous_school_level_id,
           e.previous_rate AS previous_rate,
           e.previous_rank AS previous_rank,
           e.validated_previous_year AS validated_previous_year,
           (es.enrollment_id IS NOT NULL) AS suspended,
           CASE WHEN ? = 1
                THEN EXISTS (SELECT 1 FROM ref_previous_year_students py
                              WHERE py.student_id = e.student_id)
                ELSE e.enrollment_type = 'RE_ENROLLMENT'
           END AS is_former,
           (SELECT GROUP_CONCAT(
                     COALESCE(p.phone_number, '') || COALESCE(
                       (SELECT char(30) || GROUP_CONCAT(x.e164, char(30))
                          FROM parent_secondary_phones x
                         WHERE x.parent_id = p.id), ''),
                     char(31))
              FROM student_parent sp JOIN parents p ON p.id = sp.parent_id
             WHERE sp.student_id = e.student_id) AS guardian_phones,
           (SELECT COUNT(*) FROM student_parent sp
             WHERE sp.student_id = e.student_id) AS guardian_count,
           (SELECT p.last_name
                   || COALESCE(' ' || NULLIF(TRIM(p.surname), ''), '')
                   || ' ' || p.first_name || char(31)
                   || COALESCE(p.phone_number, '')
              FROM student_parent sp JOIN parents p ON p.id = sp.parent_id
             WHERE sp.student_id = e.student_id
             ORDER BY sp.primary_guardian DESC, p.last_name, p.first_name
             LIMIT 1) AS guardian,
           -- La classe : le membre actif ; pour un élève désactivé, qui
           -- n'en a plus, sa dernière classe (avenant 5).
           (SELECT rc.name FROM ref_classroom_members cm
              JOIN ref_classrooms rc ON rc.id = cm.classroom_id
             WHERE cm.student_id = e.student_id
               AND cm.academic_year_id = e.academic_year_id
               AND (cm.status = 'ACTIVE'
                    OR (es.id IS NOT NULL AND cm.status = 'INACTIVE'))
             ORDER BY cm.status = 'ACTIVE' DESC, cm.updated_at DESC
             LIMIT 1) AS classroom_name
      FROM enrollments e
      JOIN students s ON s.id = e.student_id
      LEFT JOIN ref_school_levels sl ON sl.id = e.school_level_id
      LEFT JOIN ref_school_level_groups slg ON slg.id = e.school_level_group_id
      LEFT JOIN enrollment_suspensions es
        ON es.enrollment_id = e.id AND es.reactivated_at IS NULL
     WHERE e.academic_year_id = ?
       AND e.status NOT IN ('CANCELLED', 'PRE_REGISTERED')
  ''';

  /// Les frais de l'année par élève et par devise (U1/U2, contrat §2.5) :
  /// Σ attendu, Σ payé retenu = min(payé, attendu) créance par créance. Le
  /// payé compte les versements pas encore envoyés, comme la caisse.
  static final String _feesSql =
      '''
    SELECT student_id, currency,
           SUM(expected) AS due,
           SUM(MAX(0, MIN(paid, expected))) AS paid
      FROM (SELECT sc.student_id AS student_id, sc.currency AS currency,
                   sc.expected_amount_in_cents AS expected,
                   sc.amount_paid_in_cents
                     + ${PaymentInForceSql.pendingPaidForCharge('sc')} AS paid
              FROM student_charges sc
             WHERE sc.academic_year_id = ?)
     GROUP BY student_id, currency
  ''';

  /// La cohorte N-1 n'est jugée qu'une fois tirée en entier
  /// (`bootstrapComplete`, marqueur posé par le tirage) : une cohorte
  /// partielle ferait passer des anciens pour des nouveaux.
  Future<bool> _cohortComplete(String academicYearId) async {
    final rows = await _db.query(
      SyncMetaDao.table,
      columns: ['resource'],
      where: 'resource = ?',
      whereArgs: [
        '${EnrollmentPullRepositoryImpl.cohortResource}:$academicYearId',
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<List<FirstEnrollmentRow>> rowsOf(String academicYearId) async {
    final cohortComplete = await _cohortComplete(academicYearId);
    final rows = await _db.rawQuery(_rowsSql, [
      if (cohortComplete) 1 else 0,
      academicYearId,
    ]);
    final fees = await _feesByStudent(academicYearId);
    return [for (final r in rows) _row(r, fees)];
  }

  Future<Map<String, YearFees>> _feesByStudent(String academicYearId) async {
    final lines = <String, List<CurrencyFees>>{};
    for (final r in await _db.rawQuery(_feesSql, [academicYearId])) {
      (lines[r['student_id'] as String] ??= []).add(
        CurrencyFees(
          currency: r['currency'] as String,
          dueCents: (r['due'] as num?)?.toInt() ?? 0,
          paidCents: (r['paid'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    return {for (final e in lines.entries) e.key: YearFees(e.value)};
  }

  static FirstEnrollmentRow _row(
    Map<String, Object?> r,
    Map<String, YearFees> fees,
  ) {
    final sync = SyncState.fromDbValue(r['sync_status'] as String?);
    final guardian = (r['guardian'] as String?)?.split('\x1F');
    final startedMs = r['draft_started_at'] as int?;
    final isDraft = sync == SyncState.draft;
    return FirstEnrollmentRow(
      enrollmentId: r['enrollment_id'] as String,
      studentId: r['student_id'] as String,
      enrollmentType: r['enrollment_type'] as String? ?? '',
      lastName: r['last_name'] as String? ?? '',
      surname: r['surname'] as String? ?? '',
      firstName: r['first_name'] as String? ?? '',
      isFemale: r['gender'] == 'FEMALE',
      dateOfBirth: DateTime.tryParse(r['date_of_birth'] as String? ?? ''),
      // Un brouillon n'a pas de matricule (Q4), même amorcé depuis un
      // dossier qui en portait un.
      classicMatricule: isDraft ? null : _blankToNull(r['classic_matricule']),
      annualMatricule: isDraft ? null : _blankToNull(r['annual_matricule']),
      enrollmentDate: r['enrollment_date'] as String? ?? '',
      recordedAt: DateTime.tryParse(r['recorded_at'] as String? ?? ''),
      cycleId: r['cycle_id'] as String?,
      cycleName: r['cycle_name'] as String?,
      cycleOrder: r['cycle_order'] as int? ?? 0,
      levelId: r['level_id'] as String?,
      levelName: r['level_name'] as String?,
      levelOrder: r['level_order'] as int? ?? 0,
      classroomName: r['classroom_name'] as String?,
      guardianName: _blankToNull(guardian?.first),
      guardianPhone: guardian != null && guardian.length > 1
          ? _blankToNull(guardian[1])
          : null,
      isDraft: isDraft,
      isCompleted: r['status'] == 'COMPLETED',
      draftStage: DraftStage.fromWire(r['draft_stage'] as String?),
      draftStartedAt: startedMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(startedMs),
      isSuspended: (r['suspended'] as int? ?? 0) == 1,
      gaps: DossierCompleteness.missing(EnrollmentReadDao.completenessOf(r)),
      fees: fees[r['student_id']] ?? YearFees.none,
      isUnsynced: sync == SyncState.pendingSync || sync == SyncState.syncError,
      isFormerStudent: (r['is_former'] as int? ?? 0) == 1,
    );
  }

  static String? _blankToNull(Object? value) {
    final text = (value as String?)?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
