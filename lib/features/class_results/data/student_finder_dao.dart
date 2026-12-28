import 'package:school_app_flutter/features/classes/data/datasources/offline/composed_classroom_sql.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/student_finder_entry.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/student_finder_repository.dart';
import 'package:school_app_flutter/features/classes/domain/entities/classroom_member.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// « Retrouver un élève » : le roster de l'école déjà sur l'appareil
/// (`ref_classroom_members`, flux `classroom.members`, portée école), les
/// affectations ACTIVE de l'année. Aucune route serveur.
///
/// Le SQL ne filtre pas sur un nom : SQLite n'a pas de collation insensible
/// aux accents. Le corpus est lu une fois, la normalisation se fait en Dart.
class StudentFinderDao implements StudentFinderRepository {
  static const _table = 'ref_classroom_members';

  final Database _db;

  const StudentFinderDao(this._db);

  @override
  Future<List<StudentFinderEntry>> activeMembers(String academicYearId) async {
    final rows = await _db.rawQuery(
      'SELECT m.student_id, ${composedClassroomSql('m')} AS classroom_id, '
      'm.student_last_name, m.student_middle_name, m.student_first_name, '
      'm.student_gender '
      'FROM $_table m WHERE m.academic_year_id = ? AND m.status = ?',
      [academicYearId, 'ACTIVE'],
    );
    return [
      for (final row in rows)
        StudentFinderEntry(
          studentId: row['student_id']! as String,
          classroomId: row['classroom_id']! as String,
          nom: row['student_last_name'] as String? ?? '',
          postnom: row['student_middle_name'] as String?,
          prenom: row['student_first_name'] as String?,
          genre: ClassroomMemberGender.fromApiValue(
            row['student_gender'] as String? ?? 'OTHER',
          ),
        ),
    ];
  }
}
