import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v209 — Résultats v2, règles communes : statut et confirmation d'une
/// cote, cours sans examen, flux relus une fois.
void main() {
  sqfliteFfiInit();

  late Database db;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await db.execute('''
      CREATE TABLE cote_saisie (
        student_id TEXT NOT NULL, cours_id TEXT NOT NULL,
        colonne_id TEXT NOT NULL, classroom_id TEXT NOT NULL,
        draft_valeur REAL, sync_status TEXT NOT NULL DEFAULT 'SYNCED'
      )
    ''');
    await db.execute(
      'CREATE TABLE ref_cote_cours (student_id TEXT, valeur REAL)',
    );
    await db.execute('CREATE TABLE ref_cours (id TEXT PRIMARY KEY)');
    await db.execute(
      'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT)',
    );
  });
  tearDown(() => db.close());

  Future<Set<Object?>> columnsOf(String table) async => {
    for (final r in await db.rawQuery('PRAGMA table_info($table)')) r['name'],
  };

  test('le palier courant est au moins 209', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(209));
  });

  test(
    'les colonnes arrivent, la saisie en attente reste ; rejouable',
    () async {
      await db.insert('cote_saisie', {
        'student_id': 'e1',
        'cours_id': 'fr',
        'colonne_id': 'P1',
        'classroom_id': 'c1',
        'draft_valeur': 12.0,
        'sync_status': 'PENDING_SYNC',
      });

      await migrateTenantDatabase(db, 206);
      await migrateTenantDatabase(db, 206);

      expect(
        await columnsOf('cote_saisie'),
        containsAll([
          'server_statut',
          'server_verifiee',
          'statut_calcule',
          'draft_statut',
          'draft_verifiee',
        ]),
      );
      expect(await columnsOf('ref_cote_cours'), contains('statut'));
      expect(await columnsOf('ref_cours'), contains('sans_examen'));
      final row = (await db.query('cote_saisie')).single;
      expect((row['draft_valeur'], row['draft_verifiee']), (12.0, 0));
    },
  );

  test('seuls les curseurs des cours et des cotes repartent', () async {
    for (final resource in [
      'academics_cours',
      'academics_cours@u1',
      'academics_cotes:fr',
      'academics_cours_bootstrap@u1',
      'academics_notes:fr',
    ]) {
      await db.insert('sync_meta', {'resource': resource, 'cursor': 'x'});
    }

    await migrateTenantDatabase(db, 206);

    expect(
      {for (final r in await db.query('sync_meta')) r['resource']},
      {'academics_cours_bootstrap@u1', 'academics_notes:fr'},
    );
  });
}
