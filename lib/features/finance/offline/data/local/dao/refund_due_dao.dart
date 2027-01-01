import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/refund_due_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// La copie locale des remboursements à faire (`refund_dues`), jamais écrite
/// par la tablette. Rejouer une page ne change rien : REPLACE sur l'id.
class RefundDueDao {
  final Database _db;

  const RefundDueDao(this._db);

  static const String table = 'refund_dues';

  Future<int> applyPulled(List<RefundDueDto> items, int nowMs) async {
    if (items.isEmpty) return 0;
    final batch = _db.batch();
    for (final r in items) {
      batch.insert(table, {
        'id': r.id,
        'student_id': r.studentId,
        'academic_year_id': r.academicYearId,
        'currency': r.currency,
        'amount_in_cents': r.amountInCents,
        'status': r.status,
        'revision_id': r.revisionId,
        'created_at': r.createdAt,
        'updated_at': nowMs,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return items.length;
  }

  /// Ce qui reste à rendre à l'élève pour l'année, par devise.
  Future<MoneyBag> dueOf(String studentId, String academicYearId) async {
    final rows = await _db.query(
      table,
      columns: ['amount_in_cents', 'currency'],
      where:
          "student_id = ? AND status = 'DUE' "
          'AND (academic_year_id = ? OR academic_year_id IS NULL)',
      whereArgs: [studentId, academicYearId],
    );
    return MoneyBag.of([
      for (final r in rows)
        Money((r['amount_in_cents']! as num).toInt(), r['currency']! as String),
    ]);
  }
}
