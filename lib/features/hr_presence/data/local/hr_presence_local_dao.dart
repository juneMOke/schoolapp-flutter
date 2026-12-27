import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_gesture_dao.dart';
import 'package:school_app_flutter/features/staff/data/local/staff_attendance_write_dao.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Une année scolaire de la tablette, bornes `YYYY-MM-DD` quand le socle les
/// connaît.
typedef HrLocalSchoolYear = ({
  String name,
  String? from,
  String? to,
  bool current,
});

/// Ce que le calcul local des présences lit en plus du Pointage : les années
/// scolaires, et s'il reste quelque chose à envoyer.
class HrPresenceLocalDao {
  final DatabaseExecutor _db;

  const HrPresenceLocalDao(this._db);

  Future<List<HrLocalSchoolYear>> years(String schoolId) async {
    final rows = await _db.query(
      'ref_academic_years',
      columns: ['name', 'start_date', 'end_date', 'is_current'],
      where: 'school_id = ?',
      whereArgs: [schoolId],
      orderBy: 'start_date',
    );
    String? day(Object? value) =>
        value is String && value.length >= 10 ? value.substring(0, 10) : null;
    return [
      for (final row in rows)
        (
          name: row['name'] as String? ?? '',
          from: day(row['start_date']),
          to: day(row['end_date']),
          current: row['is_current'] == 1,
        ),
    ];
  }

  /// Un pointage ou un geste de verrou attend-il encore son envoi ? Le
  /// serveur ne le compte pas : l'écran calcule alors sur la tablette. Un
  /// envoi **refusé** n'attend plus rien, il ne retient pas l'écran.
  Future<bool> hasUnsent(String schoolId) async {
    final rows = await _db.query(
      OutboxDao.table,
      columns: ['1'],
      where: 'school_id = ? AND status = ? AND aggregate_type IN (?, ?)',
      whereArgs: [
        schoolId,
        OutboxStatus.pending.dbValue,
        StaffAttendanceWriteDao.aggregateType,
        StaffAttendanceGestureDao.aggregateType,
      ],
      limit: 1,
    );
    return rows.isNotEmpty;
  }
}
