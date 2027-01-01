import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v226 — un cours arrêté, et les cours qui se re-tirent.
void main() {
  sqfliteFfiInit();

  test('la colonne naît une fois, seul le curseur des cours repart', () async {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(226));
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute(
      'CREATE TABLE ref_cours (id TEXT PRIMARY KEY, sans_examen TEXT)',
    );
    await db.execute(
      'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT)',
    );
    for (final r in const [
      'academics_cours',
      'academics_cours@u1',
      'academics_cotes:c1',
      'academics_journal:c1',
    ]) {
      await db.insert('sync_meta', {'resource': r});
    }
    await db.insert('ref_cours', {'id': 'c1'});

    await migrateTenantDatabase(db, 225);
    await migrateTenantDatabase(db, 225);

    expect((await db.query('ref_cours')).single['arrete_le'], isNull);
    expect(
      {for (final r in await db.query('sync_meta')) r['resource']},
      {'academics_cotes:c1', 'academics_journal:c1'},
    );
  });
}
