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
        await db.insert('sync_meta', {'resource': resource, 'cursor': 'c'});
      }

      await migrateTenantDatabase(db, 215);
      await migrateTenantDatabase(db, 215);

      expect(await db.query('classroom_movements'), isEmpty);
      await db.query('ref_classroom_members', columns: ['placement']);
      await db.query('ref_classrooms', columns: ['teacher_sex']);
      final kept = await db.query('sync_meta', columns: ['resource']);
      expect(kept.map((r) => r['resource']), ['autre']);
    },
  );
}
