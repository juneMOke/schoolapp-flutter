import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_database_opener.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v217 — Classes v2 : mouvements, placement, matricule annuel.
void main() {
  sqfliteFfiInit();

  test('le palier courant est au moins 217', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(217));
  });

  test(
    'une base v215 reçoit tables et colonnes ; les flux repartent',
    () async {
      final db = await databaseFactoryFfi.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(singleInstance: false),
      );
      addTearDown(db.close);
      await createOfflineSchema(db, buildTenantSchema());
      // La base d'avant le palier.
      for (final table in [
        'classroom_movements',
        'classroom_movement_lines',
        'classroom_year_snapshots',
      ]) {
        await db.execute('DROP TABLE $table');
      }
      for (final (table, column) in [
        ('ref_classroom_members', 'placement'),
        ('ref_classroom_members', 'placed_at'),
        ('ref_classroom_members', 'annual_matriculation_number'),
        ('ref_classroom_members', 'movement_id'),
        ('classroom_transfers', 'movement_id'),
        ('ref_classrooms', 'teacher_sex'),
      ]) {
        await db.execute('ALTER TABLE $table DROP COLUMN $column');
      }
      for (final resource in ['classrooms', 'classroom_members', 'autre']) {
        await db.insert('sync_meta', {
          'resource': resource,
          'cursor': 'c',
          'synced_at': 7,
        });
      }

      await db.execute('DROP INDEX idx_ref_members_student');
      // Deux transferts v1 : l'un encore en file, l'autre refusé.
      for (final id in ['en-file', 'refusé']) {
        await db.insert('classroom_transfers', {
          'id': id,
          'student_id': 's',
          'from_classroom_id': 'a',
          'to_classroom_id': 'b',
          'school_level_id': 'l',
          'academic_year_id': 'y',
          'transferred_at': 1,
          'sync_status': 'PENDING_SYNC',
        });
        await db.insert('outbox', {
          'id': 'o-$id',
          'aggregate_type': 'CLASSROOM_TRANSFER',
          'aggregate_id': id,
          'operation': 'CREATE',
          'payload': '{}',
          'status': id == 'refusé' ? 'SYNC_ERROR' : 'PENDING',
          'created_at': 1,
        });
      }

      await migrateTenantDatabase(db, 215);
      await migrateTenantDatabase(db, 215);

      expect(await db.query('classroom_movements'), isEmpty);
      await db.query('ref_classroom_members', columns: ['placement']);
      await db.query('ref_classrooms', columns: ['teacher_sex']);
      expect(await db.query('sync_meta', orderBy: 'resource'), [
        {'resource': 'autre', 'cursor': 'c', 'synced_at': 7},
        {'resource': 'classroom_members', 'cursor': null, 'synced_at': 7},
        {'resource': 'classrooms', 'cursor': null, 'synced_at': 7},
      ]);
      expect((await db.query('classroom_transfers')).map((r) => r['id']), [
        'en-file',
      ]);
      final indexes = await db.rawQuery(
        'PRAGMA index_list(ref_classroom_members)',
      );
      expect(
        indexes.map((r) => r['name']),
        contains('idx_ref_members_student'),
      );
    },
  );
}
