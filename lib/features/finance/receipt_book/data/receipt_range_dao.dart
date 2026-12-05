import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_range.dart';

/// Les plages du carnet sur cette tablette (`receipt_ranges`) et les
/// réservations en vol (`receipt_range_requests`).
class ReceiptRangeDao {
  final Database _db;

  const ReceiptRangeDao(this._db);

  /// Numéros encore disponibles pour [deviceId] dans l'année.
  Future<int> available(String deviceId, String academicYearId) async {
    final rows = await _db.rawQuery(
      'SELECT COALESCE(SUM(last_number - next_number + 1), 0) AS n '
      'FROM receipt_ranges WHERE device_id = ? AND academic_year_id = ? '
      'AND closed_at IS NULL AND next_number <= last_number',
      [deviceId, academicYearId],
    );
    return (rows.first['n'] as num?)?.toInt() ?? 0;
  }

  /// La tablette a-t-elle déjà une trace du carnet (plage ou réservation) ?
  /// Non, alors qu'elle est enregistrée : sa base a été perdue.
  Future<bool> hasLocalState(String deviceId) async {
    final ranges = await _db.query(
      'receipt_ranges',
      columns: ['range_id'],
      where: 'device_id = ?',
      whereArgs: [deviceId],
      limit: 1,
    );
    if (ranges.isNotEmpty) return true;
    final requests = await _db.query(
      'receipt_range_requests',
      columns: ['id'],
      where: 'device_id = ?',
      whereArgs: [deviceId],
      limit: 1,
    );
    return requests.isNotEmpty;
  }

  Future<String?> pendingRequest(String deviceId, String academicYearId) async {
    final rows = await _db.query(
      'receipt_range_requests',
      columns: ['id'],
      where: 'device_id = ? AND academic_year_id = ?',
      whereArgs: [deviceId, academicYearId],
      orderBy: 'created_at',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as String;
  }

  Future<void> addRequest({
    required String id,
    required String deviceId,
    required String academicYearId,
    required int nowMs,
  }) => _db.insert('receipt_range_requests', {
    'id': id,
    'device_id': deviceId,
    'academic_year_id': academicYearId,
    'created_at': nowMs,
  });

  Future<void> dropRequest(String id) =>
      _db.delete('receipt_range_requests', where: 'id = ?', whereArgs: [id]);

  /// Garde la plage revenue et solde sa demande, d'un seul geste. Une plage
  /// déjà connue (rejeu) n'est jamais réécrite : son `next_number` a pu
  /// avancer.
  Future<void> saveRange(ReceiptRange range, String academicYearId) =>
      _db.transaction((txn) async {
        await txn.insert('receipt_ranges', {
          'range_id': range.rangeId,
          'request_id': range.requestId,
          'device_id': range.deviceId,
          'academic_year_id': academicYearId,
          'prefix': range.prefix,
          'first_number': range.first,
          'last_number': range.last,
          'next_number': range.first,
          'closed_at': range.closedAt?.toUtc().toIso8601String(),
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        await txn.delete(
          'receipt_range_requests',
          where: 'id = ?',
          whereArgs: [range.requestId],
        );
      });

  /// Les plages que cette tablette croit encore ouvertes.
  Future<List<String>> openRangeIds(String deviceId) async => [
    for (final row in await _db.query(
      'receipt_ranges',
      columns: ['range_id'],
      where: 'device_id = ? AND closed_at IS NULL',
      whereArgs: [deviceId],
    ))
      row['range_id'] as String,
  ];

  /// Close une plage : plus aucun numéro n'en sort. Ses numéros jamais servis
  /// sont inscrits non utilisés par le serveur, à la clôture.
  Future<void> markClosed(String rangeId, DateTime at) => _db.update(
    'receipt_ranges',
    {'closed_at': at.toUtc().toIso8601String()},
    where: 'range_id = ? AND closed_at IS NULL',
    whereArgs: [rangeId],
  );

  /// Close toutes les plages encore ouvertes de [deviceId] : la tablette est
  /// révoquée ou change d'id, aucun de ces numéros ne doit plus sortir.
  Future<void> closeAllOpen(String deviceId, DateTime at) => _db.update(
    'receipt_ranges',
    {'closed_at': at.toUtc().toIso8601String()},
    where: 'device_id = ? AND closed_at IS NULL',
    whereArgs: [deviceId],
  );

  /// Prend le prochain numéro, **dans la transaction de l'appelant** — celle
  /// qui écrit le versement. `null` sans plage utilisable : le ticket garde
  /// alors son numéro provisoire.
  static Future<String?> takeNext(
    DatabaseExecutor txn, {
    required String deviceId,
    required String academicYearId,
  }) async {
    final rows = await txn.query(
      'receipt_ranges',
      columns: ['range_id', 'prefix', 'next_number'],
      where:
          'device_id = ? AND academic_year_id = ? AND closed_at IS NULL '
          'AND next_number <= last_number',
      whereArgs: [deviceId, academicYearId],
      orderBy: 'first_number',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    final number = (row['next_number'] as num).toInt();
    await txn.update(
      'receipt_ranges',
      {'next_number': number + 1},
      where: 'range_id = ? AND next_number = ?',
      whereArgs: [row['range_id'], number],
    );
    return ReceiptRange.format(row['prefix'] as String, number);
  }
}
