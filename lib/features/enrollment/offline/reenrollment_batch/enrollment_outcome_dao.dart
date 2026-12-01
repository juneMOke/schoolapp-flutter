import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';

/// Un geste d'issue N-1 : `ADJOURNED` pour « ajourné », `NONE` pour lever.
class EnrollmentOutcomeGesture {
  final String previousEnrollmentId;
  final String studentId;
  final String outcome;

  const EnrollmentOutcomeGesture({
    required this.previousEnrollmentId,
    required this.studentId,
    required this.outcome,
  });
}

/// Issue N-1 posée à la main (R24) : gestes en attente, superposés à la
/// cohorte, et leur envoi par `POST /sync/enrollment-outcomes`.
class EnrollmentOutcomeDao {
  static const String table = 'enrollment_outcome_gestures';
  static const String aggregateType = 'ENROLLMENT_OUTCOME';

  final Database _db;

  const EnrollmentOutcomeDao(this._db);

  /// Écrit les gestes et UNE entrée d'outbox pour tous, dans une transaction.
  Future<void> record(
    List<EnrollmentOutcomeGesture> gestures, {
    required String entryId,
    required String schoolId,
    required String? authorId,
    required String recordedAt,
    required int nowMs,
  }) => _db.transaction((txn) async {
    for (final g in gestures) {
      await txn.insert(table, {
        'previous_enrollment_id': g.previousEnrollmentId,
        'student_id': g.studentId,
        'school_id': schoolId,
        'outcome': g.outcome,
        'recorded_at': recordedAt,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await OutboxDao(txn).enqueue(
      OutboxEntry(
        id: '$aggregateType:$entryId',
        aggregateType: aggregateType,
        aggregateId: entryId,
        operation: OutboxOperation.update,
        payload: jsonEncode({
          'authorId': ?authorId,
          'lines': [
            for (final g in gestures)
              {
                'enrollmentId': g.previousEnrollmentId,
                'studentId': g.studentId,
                'outcome': g.outcome,
                'recordedAt': recordedAt,
              },
          ],
        }),
        schoolId: schoolId,
        createdAt: nowMs,
      ),
    );
  });

  /// Le serveur a tranché [lines] : l'issue retenue passe sur la cohorte
  /// (jusqu'au prochain tirage, qui la redira), le geste s'efface.
  ///
  /// `REJECTED` efface aussi le geste, sans toucher la cohorte. Un geste plus
  /// récent saisi entre-temps (autre `recorded_at`) est gardé.
  Future<void> settle(
    List<Map<String, dynamic>> lines,
    Map<String, String> statusByEnrollment,
  ) => _db.transaction((txn) async {
    for (final line in lines) {
      final enrollmentId = line['enrollmentId'] as String;
      final status = statusByEnrollment[enrollmentId];
      if (status == 'APPLIED') {
        final outcome = line['outcome'] as String;
        await txn.update(
          'ref_previous_year_students',
          {
            'outcome': outcome == 'NONE' ? null : outcome,
            'adjourned': outcome == 'ADJOURNED' ? 1 : 0,
          },
          where: 'previous_enrollment_id = ?',
          whereArgs: [enrollmentId],
        );
      }
      await txn.delete(
        table,
        where: 'previous_enrollment_id = ? AND recorded_at = ?',
        whereArgs: [enrollmentId, line['recordedAt']],
      );
    }
  });
}
