import 'package:school_app_flutter/core/database/offline_database_opener.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

const kYear = 'year-1';
const kLevel = 'level-1';
const kSchool = 'school-1';

Future<Database> openSchoolDb() async {
  sqfliteFfiInit();
  final db = await databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(singleInstance: false),
  );
  await createOfflineSchema(db, buildTenantSchema());
  return db;
}

Future<void> seedLevel(
  Database db, {
  String id = kLevel,
  String name = '1ère primaire',
  String code = 'P1',
  String cycleId = 'cycle-1',
  String cycleName = 'Primaire',
  String cycleCode = 'PRIM',
  int order = 0,
  List<String> classrooms = const ['A', 'B'],
}) async {
  await db.insert('ref_school_level_groups', {
    'id': cycleId,
    'name': cycleName,
    'code': cycleCode,
    'display_order': order,
    'academic_year_id': kYear,
  }, conflictAlgorithm: ConflictAlgorithm.replace);
  await db.insert('ref_school_levels', {
    'id': id,
    'name': name,
    'code': code,
    'catalog_level_code': code,
    'level_group_id': cycleId,
    'display_order': order,
  });
  for (final letter in classrooms) {
    await db.insert('ref_classrooms', {
      'id': '$id-$letter',
      'academic_year_id': kYear,
      'school_level_id': id,
      'name': '$name $letter',
    });
  }
}

/// Un élève inscrit, dossier complet et connu du serveur.
Future<void> seedStudent(
  Database db,
  String id, {
  String gender = 'FEMALE',
  String levelId = kLevel,
  String status = 'COMPLETED',
  String syncStatus = 'SYNCED',
}) async {
  await db.insert('students', {
    'id': id,
    'first_name': 'Prénom',
    'last_name': 'NOM $id',
    'surname': 'POST',
    'gender': gender,
    'date_of_birth': '2018-01-01',
    'sync_status': syncStatus,
  });
  await db.insert('enrollments', {
    'id': 'e-$id',
    'student_id': id,
    'academic_year_id': kYear,
    'school_level_id': levelId,
    'enrollment_type': 'FIRST_ENROLLMENT',
    'status': status,
    'enrollment_date': '2026-09-01',
    'annual_matriculation_number': 'MAT-$id',
    'sync_status': syncStatus,
  });
}

Map<String, Object?> memberJson(
  String studentId,
  String classroomId, {
  String? placement = 'DISTRIBUTION',
  String status = 'ACTIVE',
}) => {
  'id': 'm-$studentId',
  'studentId': studentId,
  'classroomId': classroomId,
  'academicYearId': kYear,
  'studentFirstName': 'Prénom',
  'studentLastName': 'NOM $studentId',
  'studentMiddleName': 'POST',
  'studentGender': 'FEMALE',
  'status': status,
  'placement': placement,
  'placedAt': '2026-09-02T08:00:00Z',
  'annualMatriculationNumber': 'MAT-$studentId',
};
