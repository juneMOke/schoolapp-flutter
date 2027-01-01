import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Ce que le serveur sait de l'inscription d'un élève à placer.
enum EnrollmentStanding {
  /// Il la connaît : c'est à lui de juger.
  known,

  /// Elle n'est pas encore partie.
  awaited,

  /// Refusée pour doublon : l'agent va rattacher l'élève, son placement
  /// l'attend (contrat F2).
  repairable,

  /// Refusée : l'élève sort du lot (contrat F3).
  refused,
}

typedef EnrollmentStandings =
    Future<Map<String, EnrollmentStanding>> Function(
      Iterable<String> studentIds,
      String academicYearId,
    );

/// Lit l'état des inscriptions d'un lot en une requête.
///
/// Un dossier déjà accepté puis modifié, et dont la **modification** est
/// refusée, reste connu du serveur : `synced_at` le dit, pas `sync_status`.
class ClassroomMovementEnrollments {
  final DatabaseExecutor _db;

  const ClassroomMovementEnrollments(this._db);

  static const _chunk = 400;

  /// Du plus décisif au moins décisif, quand un élève a plusieurs dossiers.
  static const _priority = [
    EnrollmentStanding.awaited,
    EnrollmentStanding.known,
    EnrollmentStanding.repairable,
    EnrollmentStanding.refused,
  ];

  Future<Map<String, EnrollmentStanding>> call(
    Iterable<String> studentIds,
    String academicYearId,
  ) async {
    final ids = studentIds.toSet().toList(growable: false);
    // Sans dossier sur la tablette, l'élève vient du serveur.
    final result = {for (final id in ids) id: EnrollmentStanding.known};
    final seen = <String>{};
    for (var start = 0; start < ids.length; start += _chunk) {
      final chunk = ids.skip(start).take(_chunk).toList(growable: false);
      final rows = await _db.rawQuery(
        'SELECT student_id, sync_status, synced_at, review_note '
        'FROM enrollments WHERE academic_year_id = ? '
        "AND status <> 'CANCELLED' "
        'AND student_id IN (${List.filled(chunk.length, '?').join(', ')})',
        [academicYearId, ...chunk],
      );
      for (final row in rows) {
        final id = row['student_id']! as String;
        final standing = _standingOf(row);
        final best = seen.add(id) ? standing : result[id]!;
        result[id] = _priority.indexOf(standing) < _priority.indexOf(best)
            ? standing
            : best;
      }
    }
    return result;
  }

  static EnrollmentStanding _standingOf(Map<String, Object?> row) {
    final state = SyncState.fromDbValue(row['sync_status'] as String?);
    if (state == SyncState.synced) return EnrollmentStanding.known;
    if (state == SyncState.pendingSync) return EnrollmentStanding.awaited;
    if (row['synced_at'] != null) return EnrollmentStanding.known;
    if (state != SyncState.syncError) return EnrollmentStanding.awaited;
    return row['review_note'] == null
        ? EnrollmentStanding.refused
        : EnrollmentStanding.repairable;
  }
}
