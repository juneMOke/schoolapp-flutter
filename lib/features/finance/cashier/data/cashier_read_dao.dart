import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/payment_in_force_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// La liste de l'Encaissement v2, lue sur la tablette : les inscrits de
/// l'année et, par devise, ce qu'ils ont payé et ce qui leur reste.
///
/// Une seule requête pour toute l'année (300 à 1 500 élèves) : le filtre par
/// cycle, classe et nom se fait ensuite en mémoire, à chaque frappe.
class CashierReadDao {
  final Database _db;

  const CashierReadDao(this._db);

  static final String _rowsSql = '''
    SELECT e.id AS enrollment_id, e.student_id AS student_id,
           s.first_name AS first_name, s.last_name AS last_name,
           s.surname AS surname,
           COALESCE(NULLIF(e.annual_matriculation_number, ''),
                    NULLIF(s.matriculation_number, '')) AS matricule,
           s.matriculation_number AS classic_matricule,
           e.school_level_id AS level_id, sl.name AS level_name,
           COALESCE(sl.display_order, 0) AS level_order,
           e.school_level_group_id AS cycle_id, slg.name AS cycle_name,
           slg.code AS cycle_code,
           COALESCE(slg.display_order, 0) AS cycle_order,
           (es.enrollment_id IS NOT NULL) AS suspended
      FROM enrollments e
      JOIN students s ON s.id = e.student_id
      LEFT JOIN ref_school_levels sl ON sl.id = e.school_level_id
      LEFT JOIN ref_school_level_groups slg ON slg.id = e.school_level_group_id
      LEFT JOIN enrollment_suspensions es
        ON es.enrollment_id = e.id AND es.reactivated_at IS NULL
     WHERE e.academic_year_id = ?
       AND e.status NOT IN ('CANCELLED', 'PRE_REGISTERED')
       AND e.sync_status <> 'DRAFT'
  ''';

  // Une ligne par CRÉANCE dans la sous-requête (payé local composé une seule
  // fois), sommée par (élève, devise) avec le plancher par créance.
  static final String _moneySql =
      '''
    SELECT c.student_id AS student_id, c.currency AS currency,
           SUM(c.paid) AS paid,
           SUM(MAX(0, c.expected - c.paid)) AS remaining
      FROM (
        SELECT sc.student_id AS student_id, sc.currency AS currency,
               COALESCE(sc.expected_amount_in_cents, 0) AS expected,
               COALESCE(sc.amount_paid_in_cents, 0)
                 + ${PaymentInForceSql.pendingPaidForCharge('sc')} AS paid
          FROM student_charges sc
         WHERE (sc.academic_year_id = ? OR sc.academic_year_id IS NULL)
           AND sc.status <> 'CANCELLED'
      ) c
     GROUP BY c.student_id, c.currency
  ''';

  Future<List<CashierStudent>> studentsOf(String academicYearId) async {
    final rows = await _db.rawQuery(_rowsSql, [academicYearId]);
    final money = await _db.rawQuery(_moneySql, [academicYearId]);

    final paid = <String, List<Money>>{};
    final remaining = <String, List<Money>>{};
    for (final m in money) {
      final studentId = m['student_id'] as String;
      final currency = CurrencyCode.normalize((m['currency'] as String?) ?? '');
      if (currency.isEmpty) continue;
      (paid[studentId] ??= []).add(
        Money.parse((m['paid'] as int?) ?? 0, currency),
      );
      (remaining[studentId] ??= []).add(
        Money.parse((m['remaining'] as int?) ?? 0, currency),
      );
    }

    return [
      for (final r in rows)
        CashierStudent(
          studentId: r['student_id'] as String,
          enrollmentId: r['enrollment_id'] as String,
          lastName: (r['last_name'] as String?) ?? '',
          surname: (r['surname'] as String?) ?? '',
          firstName: (r['first_name'] as String?) ?? '',
          matricule: r['matricule'] as String?,
          classicMatricule: r['classic_matricule'] as String?,
          levelId: r['level_id'] as String?,
          levelName: r['level_name'] as String?,
          levelOrder: (r['level_order'] as int?) ?? 0,
          cycleId: r['cycle_id'] as String?,
          cycleName: r['cycle_name'] as String?,
          cycleCode: r['cycle_code'] as String?,
          cycleOrder: (r['cycle_order'] as int?) ?? 0,
          suspended: ((r['suspended'] as int?) ?? 0) == 1,
          paid: MoneyBag.of(paid[r['student_id']] ?? const []),
          remaining: MoneyBag.of(remaining[r['student_id']] ?? const []),
        ),
    ];
  }

  /// « Encaissé aujourd'hui » à ce guichet (spec D1, contrat §2.4) : les
  /// versements **en espèces** de cette tablette ([deviceId]) dont la
  /// perception tombe dans [from, to[ (bornes UTC de la journée de Kinshasa),
  /// en vigueur ; montants perçus (tenders) par devise.
  Future<({int receipts, MoneyBag amounts})> collectedOn({
    required String deviceId,
    required DateTime from,
    required DateTime to,
  }) async {
    final bounds = [
      deviceId,
      from.toUtc().toIso8601String(),
      to.toUtc().toIso8601String(),
    ];
    final where =
        "p.device_id = ? AND p.method = 'CASH' "
        'AND p.paid_at >= ? AND p.paid_at < ? '
        'AND ${PaymentInForceSql.inForce('p')}';
    final count = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM payments p WHERE $where',
      bounds,
    );
    final sums = await _db.rawQuery(
      'SELECT t.currency AS currency, SUM(t.amount_in_cents) AS amount '
      'FROM payment_tenders t JOIN payments p ON p.id = t.payment_id '
      'WHERE $where GROUP BY t.currency',
      bounds,
    );
    return (
      receipts: (count.first['n'] as int?) ?? 0,
      amounts: MoneyBag.of([
        for (final r in sums)
          Money.parse(
            (r['amount'] as int?) ?? 0,
            CurrencyCode.normalize((r['currency'] as String?) ?? ''),
          ),
      ]),
    );
  }
}
