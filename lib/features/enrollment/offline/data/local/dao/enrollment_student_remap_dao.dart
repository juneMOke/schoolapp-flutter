import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';

/// Issue d'un rattachement (refus `DUPLICATE_STUDENT`).
enum StudentRemapOutcome {
  /// L'élève refusé est devenu l'élève existant ; le dossier repart.
  remapped,

  /// L'élève existant a déjà un dossier de cette année sur l'appareil : on ne
  /// fabrique pas un second dossier, l'agent ouvre le sien (et le réactive,
  /// R19).
  targetAlreadyEnrolled,

  /// Le dossier n'existe pas (ou plus) sur l'appareil.
  notFound,
}

/// Rattache un dossier saisi hors ligne, refusé `DUPLICATE_STUDENT`, à
/// l'élève que le serveur a reconnu (contrat Inscriptions v1 : réécriture
/// LOCALE, pas d'alias serveur).
///
/// Sûr parce que **rien de l'élève refusé n'existe au serveur** : la
/// transaction de l'agrégat a été annulée, et un versement poussé sur cet id
/// n'y trouve aucune créance (422 avant toute écriture). Les créances
/// provisoires et les versements de l'appareil suivent donc l'élève ; le
/// serveur les résout par clé métier (élève, tarif, année).
///
/// Tout tient dans UNE transaction : chaque table qui porte `student_id`,
/// la ligne `students`, les charges d'outbox non acquittées (agrégat,
/// versements, photo, pièces) qui citent l'ancien id ; puis le dossier
/// repasse en file, avant les versements qui l'attendent (garde de
/// dépendance).
class EnrollmentStudentRemapDao {
  final Database _db;

  const EnrollmentStudentRemapDao(this._db);

  /// Tables jamais réécrites ici : la file a son propre traitement, les
  /// méta-données de synchronisation ne citent pas d'élève.
  static const _skipped = {'outbox', 'sync_meta', 'students'};

  Future<StudentRemapOutcome> remap({
    required String enrollmentId,
    required String toStudentId,
    required int nowMs,
  }) => _db.transaction((txn) async {
    final rows = await txn.query(
      'enrollments',
      columns: ['student_id', 'academic_year_id'],
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    if (rows.isEmpty) return StudentRemapOutcome.notFound;
    final from = rows.single['student_id'] as String;
    final yearId = rows.single['academic_year_id'] as String;
    if (from == toStudentId) return StudentRemapOutcome.remapped;

    final already = await txn.query(
      'enrollments',
      columns: ['id'],
      where: 'student_id = ? AND academic_year_id = ? AND id <> ?',
      whereArgs: [toStudentId, yearId, enrollmentId],
      limit: 1,
    );
    if (already.isNotEmpty) return StudentRemapOutcome.targetAlreadyEnrolled;

    // Les entrées de la file qui citent l'élève refusé, AVANT réécriture :
    // seules elles seront remises en file (une entrée refusée de l'élève
    // existant reste refusée).
    final affectedEntries = [
      for (final r in await txn.rawQuery(
        'SELECT id FROM ${OutboxDao.table} '
        "WHERE status <> ? AND (payload LIKE '%' || ? || '%' "
        'OR aggregate_id = ?)',
        [OutboxStatus.acked.dbValue, from, from],
      ))
        r['id'] as String,
    ];

    // 0. Les liens tuteurs : l'élève existant garde SON tuteur principal et
    //    SON contact d'urgence (index partiels, au plus un par élève). Le
    //    lien qui arrive cède le drapeau au lieu d'être perdu.
    for (final flag in const ['primary_guardian', 'emergency_contact']) {
      final held = await txn.query(
        'student_parent',
        columns: ['parent_id'],
        where: 'student_id = ? AND $flag = 1',
        whereArgs: [toStudentId],
        limit: 1,
      );
      if (held.isNotEmpty) {
        await txn.update(
          'student_parent',
          {flag: 0},
          where: 'student_id = ?',
          whereArgs: [from],
        );
      }
    }

    // 1. Chaque table métier qui cite l'élève. `OR IGNORE` puis purge : un
    //    lien déjà présent pour l'élève existant (tuteur commun) n'est pas
    //    doublé, il est gardé.
    final tables = await txn.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table' "
      "AND name NOT LIKE 'sqlite_%'",
    );
    for (final t in tables) {
      final table = t['name'] as String;
      if (_skipped.contains(table)) continue;
      final columns = await txn.rawQuery('PRAGMA table_info($table)');
      if (!columns.any((c) => c['name'] == 'student_id')) continue;
      await txn.rawUpdate(
        'UPDATE OR IGNORE $table SET student_id = ? WHERE student_id = ?',
        [toStudentId, from],
      );
      await txn.delete(table, where: 'student_id = ?', whereArgs: [from]);
    }

    // 2. La ligne de l'élève : renommée, ou retirée si l'élève existant est
    //    déjà sur l'appareil (sa fiche fait foi).
    final target = await txn.query(
      'students',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [toStudentId],
      limit: 1,
    );
    if (target.isEmpty) {
      await txn.update(
        'students',
        {
          'id': toStudentId,
          'sync_status': SyncState.pendingSync.dbValue,
          'sync_error': null,
        },
        where: 'id = ?',
        whereArgs: [from],
      );
    } else {
      await txn.delete('students', where: 'id = ?', whereArgs: [from]);
    }

    // 3. La file : toute charge non acquittée qui cite l'ancien id.
    await txn.rawUpdate(
      'UPDATE ${OutboxDao.table} '
      'SET payload = REPLACE(payload, ?, ?), '
      'aggregate_id = REPLACE(aggregate_id, ?, ?) '
      "WHERE status <> ? AND (payload LIKE '%' || ? || '%' "
      'OR aggregate_id = ?)',
      [
        from,
        toStudentId,
        from,
        toStudentId,
        OutboxStatus.acked.dbValue,
        from,
        from,
      ],
    );

    // 4. Le dossier repart, et ce qui avait échoué avec lui.
    await txn.update(
      'enrollments',
      {
        'sync_status': SyncState.pendingSync.dbValue,
        'sync_error': null,
        'review_note': null,
        'updated_at': nowMs,
      },
      where: 'id = ?',
      whereArgs: [enrollmentId],
    );
    for (final id in affectedEntries) {
      await txn.update(
        OutboxDao.table,
        {
          'status': OutboxStatus.pending.dbValue,
          'attempts': 0,
          'next_attempt_at': 0,
          'last_error': null,
        },
        where: 'id = ? AND status = ?',
        whereArgs: [id, OutboxStatus.syncError.dbValue],
      );
    }
    return StudentRemapOutcome.remapped;
  });
}
