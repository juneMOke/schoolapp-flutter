import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v225 — ce que la direction dit du journal.
void main() {
  sqfliteFfiInit();

  test('la table naît une fois et garde ses lignes au rejeu', () async {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(225));
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await migrateTenantDatabase(db, 224);
    await db.insert('journal_suivi', {
      'id': 'r',
      'type': 'REMARQUE',
      'jour': '2027-01-11',
      'fait_le': '2027-01-12T08:00:00Z',
      'updated_at': 1,
    });
    await migrateTenantDatabase(db, 224);
    final row = (await db.query('journal_suivi')).single;
    expect(row['actif'], 1);
    expect(row['sync_status'], 'SYNCED');
  });
}
