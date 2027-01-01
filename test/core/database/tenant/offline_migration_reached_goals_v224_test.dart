import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v224 — les objectifs atteints par classe.
void main() {
  sqfliteFfiInit();

  test('la table naît une fois et garde ses lignes au rejeu', () async {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(224));
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await migrateTenantDatabase(db, 223);
    await db.insert('objectif_atteint', {
      'id': 'o',
      'cours_id': 'c',
      'chapitre_id': 'ch',
      'objectif_id': 'g',
      'atteint': 1,
      'updated_at': 1,
    });
    await migrateTenantDatabase(db, 223);
    final row = (await db.query('objectif_atteint')).single;
    expect(row['atteint'], 1);
    expect(row['sync_status'], 'PENDING_SYNC');
  });
}
