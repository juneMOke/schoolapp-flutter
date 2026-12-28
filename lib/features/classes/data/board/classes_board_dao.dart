import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/classes/data/board/teacher_identity.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_builder.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_rows.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_sql.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Lit en une fois l'année entière : cycles, niveaux, classes, élèves placés
/// et à placer. Les écrans filtrent ensuite en mémoire.
class ClassesBoardDao {
  final Database _db;

  const ClassesBoardDao(this._db);

  /// Dans une transaction de lecture : un tirage qui passe entre deux requêtes
  /// montrerait un élève deux fois, ou pas du tout.
  Future<ClassesBoard> read(String academicYearId) =>
      _db.transaction((txn) async {
        final (pending, awaiting) = await _pending(txn, academicYearId);
        return ClassesBoardBuilder.build(
          ClassesBoardRows(
            academicYearId: academicYearId,
            levels: await levelsOf(txn, academicYearId),
            classrooms: await _classrooms(txn, academicYearId),
            members: await _members(txn, academicYearId),
            enrolled: await _enrolled(txn, academicYearId),
            suspensions: await suspensionsOf(txn, academicYearId),
            pending: pending,
            awaiting: awaiting,
            cancelled: await _cancelled(txn, academicYearId),
          ),
        );
      });

  /// Les classes de l'enseignant [uid] : celles des cours qu'il a tirés, et
  /// celles dont il est titulaire, même sans y donner cours.
  Future<Set<String>> classroomsOf(String uid) async {
    // Sans compte connu, les cours sans propriétaire parleraient à sa place.
    if (uid.isEmpty) return const {};
    final rows = await _db.rawQuery(
      'SELECT classroom_id AS id FROM ref_cours WHERE owner_uid = ? '
      'UNION SELECT c.id FROM ref_classrooms c '
      'JOIN ${SyncMetaDao.table} m ON m.cursor = c.teacher_id '
      'WHERE m.resource = ?',
      [uid, TeacherIdentity.keyOf(uid)],
    );
    return {for (final r in rows) r['id']! as String};
  }

  static Future<List<LevelRow>> levelsOf(
    DatabaseExecutor db,
    String yearId,
  ) async {
    final rows = await db.rawQuery(
      'SELECT l.id, l.name, l.code, l.catalog_level_code, '
      'g.id AS cycle_id, g.name AS cycle_name, g.code AS cycle_code '
      'FROM ref_school_levels l '
      'JOIN ref_school_level_groups g ON g.id = l.level_group_id '
      'WHERE g.academic_year_id = ? '
      'ORDER BY g.display_order, g.name, l.display_order, l.name',
      [yearId],
    );
    return [
      for (final r in rows)
        (
          id: r['id']! as String,
          name: r['name']! as String,
          code: r['code'] as String? ?? '',
          catalogCode: r['catalog_level_code'] as String?,
          cycleId: r['cycle_id']! as String,
          cycleName: r['cycle_name'] as String? ?? '',
          cycleCode: r['cycle_code'] as String? ?? '',
        ),
    ];
  }

  Future<List<ClassroomDto>> _classrooms(Transaction txn, String yearId) async {
    final rows = await txn.query(
      'ref_classrooms',
      where: 'academic_year_id = ?',
      whereArgs: [yearId],
    );
    return rows.map(ClassroomDto.fromMap).toList(growable: false);
  }

  Future<List<ClassroomMemberDto>> _members(
    Transaction txn,
    String yearId,
  ) async {
    final rows = await txn.query(
      ClassroomMovementSql.members,
      where: 'academic_year_id = ?',
      whereArgs: [yearId],
    );
    return rows.map(ClassroomMemberDto.fromMap).toList(growable: false);
  }

  /// Seuls les dossiers complets se placent ; un brouillon ou une simple
  /// pré-inscription n'a pas de classe à attendre.
  Future<List<EnrolledRow>> _enrolled(Transaction txn, String yearId) async {
    final rows = await txn.rawQuery(
      '''
      SELECT e.id AS enrollment_id, e.student_id, e.school_level_id,
             e.annual_matriculation_number, s.first_name, s.last_name,
             s.surname, s.gender, s.date_of_birth,
             p.last_name AS p_last, p.surname AS p_surname,
             p.first_name AS p_first, p.phone_number AS p_phone,
             sp.relationship_type
        FROM enrollments e
        JOIN students s ON s.id = e.student_id
        LEFT JOIN student_parent sp ON sp.rowid = (
             SELECT x.rowid FROM student_parent x JOIN parents xp
                 ON xp.id = x.parent_id
              WHERE x.student_id = e.student_id
              ORDER BY x.primary_guardian DESC, xp.last_name, xp.first_name
              LIMIT 1)
        LEFT JOIN parents p ON p.id = sp.parent_id
       WHERE e.academic_year_id = ? AND e.status = 'COMPLETED'
         AND e.sync_status <> 'DRAFT' AND e.school_level_id IS NOT NULL
       ORDER BY e.id
      ''',
      [yearId],
    );
    return [
      for (final r in rows)
        (
          studentId: r['student_id']! as String,
          enrollmentId: r['enrollment_id']! as String,
          levelId: r['school_level_id']! as String,
          lastName: r['last_name'] as String? ?? '',
          surname: r['surname'] as String? ?? '',
          firstName: r['first_name'] as String? ?? '',
          gender: r['gender'] as String?,
          matricule: _text(r['annual_matriculation_number']),
          birthDate: DateTime.tryParse(r['date_of_birth'] as String? ?? ''),
          guardian: r['p_last'] == null && r['p_first'] == null
              ? null
              : BoardGuardian(
                  lastName: r['p_last'] as String? ?? '',
                  surname: r['p_surname'] as String? ?? '',
                  firstName: r['p_first'] as String? ?? '',
                  relationship: r['relationship_type'] as String?,
                  phone: _text(r['p_phone']),
                ),
        ),
    ];
  }

  static String? _text(Object? value) {
    final text = (value as String?)?.trim() ?? '';
    return text.isEmpty ? null : text;
  }

  static Future<Map<String, BoardSuspension>> suspensionsOf(
    DatabaseExecutor txn,
    String yearId,
  ) async {
    final rows = await txn.query(
      'enrollment_suspensions',
      columns: ['student_id', 'suspended_at', 'reason', 'precision'],
      where: 'academic_year_id = ? AND reactivated_at IS NULL',
      whereArgs: [yearId],
    );
    return {
      for (final r in rows)
        r['student_id']! as String: BoardSuspension(
          since: DateTime.tryParse(
            r['suspended_at'] as String? ?? '',
          )?.toLocal(),
          reason: SuspensionReason.fromWire(r['reason'] as String?),
          precision: _text(r['precision']),
        ),
    };
  }

  /// Les changements de classe non accusés (le plus récent gagne), v1 compris,
  /// et tous les élèves d'un mouvement en attente.
  Future<(Map<String, PendingMove>, Set<String>)> _pending(
    Transaction txn,
    String yearId,
  ) async {
    final transfers = await txn.rawQuery(
      'SELECT t.student_id, t.to_classroom_id, m.kind '
      'FROM ${ClassroomMovementSql.transfers} t '
      'LEFT JOIN ${ClassroomMovementSql.movements} m ON m.id = t.movement_id '
      'WHERE t.academic_year_id = ? AND t.sync_status <> ? '
      'ORDER BY t.transferred_at',
      [yearId, ClassroomMovementSql.synced],
    );
    final moves = <String, PendingMove>{
      for (final r in transfers)
        r['student_id']! as String: (
          classroomId: r['to_classroom_id']! as String,
          kind:
              MovementKind.fromWire(r['kind'] as String?) ??
              MovementKind.transfer,
        ),
    };
    final lines = await txn.rawQuery(
      'SELECT DISTINCT l.student_id FROM ${ClassroomMovementSql.lines} l '
      'JOIN ${ClassroomMovementSql.movements} m ON m.id = l.movement_id '
      'WHERE m.academic_year_id = ? AND m.sync_status = ? '
      'AND l.outcome IS NULL',
      [yearId, ClassroomMovementSql.pending],
    );
    return (
      moves,
      {...moves.keys, for (final r in lines) r['student_id']! as String},
    );
  }

  Future<Set<String>> _cancelled(Transaction txn, String yearId) async {
    final rows = await txn.rawQuery(
      'SELECT student_id FROM enrollments WHERE academic_year_id = ? '
      "GROUP BY student_id HAVING SUM(status <> 'CANCELLED') = 0",
      [yearId],
    );
    return {for (final r in rows) r['student_id']! as String};
  }
}
