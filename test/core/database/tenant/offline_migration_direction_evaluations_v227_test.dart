import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v227 — le maximum vu avec chaque note, le geste de la direction, et
/// les évaluations qui se re-tirent.
void main() {
  sqfliteFfiInit();

  test('colonnes ajoutées une fois, notes en attente gardées', () async {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(227));
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute('CREATE TABLE evaluation (id TEXT PRIMARY KEY)');
    await db.execute(
      'CREATE TABLE note_evaluation (id TEXT PRIMARY KEY, points_obtenus REAL)',
    );
    await db.execute(
      'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT)',
    );
    await db.insert('evaluation', {'id': 'e1'});
    await db.insert('note_evaluation', {'id': 'n1', 'points_obtenus': 12.0});
    for (final r in const ['academics_evaluations:c1', 'academics_notes:c1']) {
      await db.insert('sync_meta', {'resource': r, 'cursor': 'x'});
    }

    await migrateTenantDatabase(db, 226);
    await migrateTenantDatabase(db, 226);

    final note = (await db.query('note_evaluation')).single;
    expect((note['points_obtenus'], note['max_points']), (12.0, null));
    expect(
      (await db.query('evaluation')).single.keys,
      containsAll(['direction_gesture', 'direction_by', 'direction_at']),
    );
    expect(
      {for (final r in await db.query('sync_meta')) r['resource']: r['cursor']},
      {'academics_evaluations:c1': null, 'academics_notes:c1': 'x'},
    );
  });
}
