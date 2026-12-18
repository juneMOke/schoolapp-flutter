import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Un dossier confirmé et accusé : élève `s1`, inscription `e1` (COMPLETED,
/// SYNCED, année `ay-1`), un tuteur `p1` sans numéro.
Future<void> seedSyncedDossier(Database db, {int firstSchooling = 0}) async {
  final synced = SyncState.synced.dbValue;
  await db.insert('students', {
    'id': 's1',
    'first_name': 'Amina',
    'last_name': 'MOKE',
    'surname': 'ILUNGA',
    'gender': 'FEMALE',
    'date_of_birth': '2015-04-02',
    'municipality': 'Gombe',
    'neighborhood': 'Batetela',
    'sync_status': synced,
    'updated_at': 100,
  });
  await db.insert('enrollments', {
    'id': 'e1',
    'student_id': 's1',
    'enrollment_type': 'NEW_ENROLLMENT',
    'status': 'COMPLETED',
    'academic_year_id': 'ay-1',
    'school_level_id': 'lvl-p3',
    'enrollment_date': '2026-09-02',
    'first_schooling': firstSchooling,
    'sync_status': synced,
    'synced_at': 100,
    'updated_at': 100,
  });
  await db.insert('parents', {
    'id': 'p1',
    'first_name': 'SARAH',
    'last_name': 'MOKE',
    'sync_status': synced,
    'updated_at': 100,
  });
  await db.insert('student_parent', {
    'student_id': 's1',
    'parent_id': 'p1',
    'relationship_type': 'MOTHER',
  });
}

/// Un autre tuteur, d'un autre élève, qui porte déjà [phone].
Future<void> seedOtherParent(Database db, {required String phone}) async {
  await db.insert('parents', {
    'id': 'p-other',
    'first_name': 'JEAN',
    'last_name': 'KABILA',
    'phone_number': phone,
    'sync_status': SyncState.synced.dbValue,
    'updated_at': 100,
  });
}
