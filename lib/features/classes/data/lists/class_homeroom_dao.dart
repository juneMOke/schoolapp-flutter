import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Pose sur la tablette le titulaire que le serveur vient d'enregistrer, sans
/// attendre la descente des classes.
class ClassHomeroomDao {
  final Database _db;

  const ClassHomeroomDao(this._db);

  /// Seules les colonnes du titulaire : le reste appartient à la descente.
  Future<void> apply(ClassroomDto saved) => _db.update(
    'ref_classrooms',
    {
      'teacher_id': saved.teacherId,
      'teacher_first_name': saved.teacherFirstName,
      'teacher_last_name': saved.teacherLastName,
      'teacher_middle_name': saved.teacherMiddleName,
      'teacher_sex': saved.teacherSex,
    },
    where: 'id = ?',
    whereArgs: [saved.id],
  );
}
