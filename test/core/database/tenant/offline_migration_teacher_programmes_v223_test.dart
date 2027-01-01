import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/schema/teacher_programme_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v223 — les programmes de l'enseignant et la leçon d'une séance.
void main() {
  sqfliteFfiInit();

  test('le palier courant est au moins 221', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(223));
  });

  test(
    'ajoute sans rien perdre, re-tire le journal seul, et se rejoue',
    () async {
      final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
      addTearDown(db.close);
      await db.execute(
        'CREATE TABLE journal_seance (id TEXT PRIMARY KEY, contenu TEXT, '
        'sync_status TEXT)',
      );
      await db.insert('journal_seance', {
        'id': 's',
        'contenu': 'Fractions',
        'sync_status': 'PENDING_SYNC',
      });
      await db.execute(
        'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT, '
        'synced_at INTEGER)',
      );
      for (final r in ['academics_journal:c', 'academics_notes:c']) {
        await db.insert('sync_meta', {'resource': r, 'cursor': 'x'});
      }

      await migrateTenantDatabase(db, 222);
      await migrateTenantDatabase(db, 222);

      expect((await db.query('journal_seance')).single, {
        'id': 's',
        'contenu': 'Fractions',
        'sync_status': 'PENDING_SYNC',
        'lecon_id': null,
        'lecon_terminee': 0,
      });
      final cursors = {
        for (final row in await db.query('sync_meta'))
          row['resource']: row['cursor'],
      };
      expect(cursors, {'academics_journal:c': null, 'academics_notes:c': 'x'});
      for (final table in teacherProgrammeTables) {
        expect(await db.query(table.name), isEmpty);
      }
    },
  );

  test('une base sans journal traverse le palier', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await migrateTenantDatabase(db, 222);
    expect(await db.query('programme_matiere'), isEmpty);
  });
}
