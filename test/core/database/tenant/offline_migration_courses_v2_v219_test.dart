import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:school_app_flutter/features/academics/data/datasources/offline/academics_local_data_source.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v219 — Cours v2 : une évaluation et une note déjà là gardent tout,
/// et l'évaluation est réputée annoncée.
void main() {
  sqfliteFfiInit();

  test('le palier courant est au moins 219', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(219));
  });

  test('ajoute les colonnes sans rien perdre, et se rejoue', () async {
    final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    addTearDown(db.close);
    await db.execute('''
      CREATE TABLE evaluation (
        id TEXT PRIMARY KEY, cours_id TEXT NOT NULL, type TEXT NOT NULL,
        eval_date INTEGER NOT NULL, max_points REAL NOT NULL,
        poids INTEGER NOT NULL, updated_at INTEGER NOT NULL,
        sync_status TEXT NOT NULL, titre TEXT, sujet_max_points REAL)
    ''');
    await db.execute('''
      CREATE TABLE note_evaluation (
        id TEXT PRIMARY KEY, evaluation_id TEXT, student_id TEXT,
        points_obtenus REAL, statut TEXT)
    ''');
    await db.insert('evaluation', {
      'id': 'e',
      'cours_id': 'c',
      'type': 'INTERRO',
      'eval_date': 1,
      'max_points': 10,
      'poids': 1,
      'updated_at': 1,
      'sync_status': 'SYNCED',
      'titre': 'Interrogation 1',
    });
    await db.insert('note_evaluation', {
      'id': 'n',
      'evaluation_id': 'e',
      'student_id': 's',
      'points_obtenus': 7.25,
      'statut': 'NOTEE',
    });

    await db.execute(
      'CREATE TABLE sync_meta (resource TEXT PRIMARY KEY, cursor TEXT, '
      'synced_at INTEGER)',
    );
    for (final r in ['academics_evaluations:c', 'academics_notes:c']) {
      await db.insert('sync_meta', {
        'resource': r,
        'cursor': 'x',
        'synced_at': 1,
      });
    }

    await migrateTenantDatabase(db, 218);
    await migrateTenantDatabase(db, 218);

    final row = (await AcademicsLocalDataSource(db).getEvaluation('e'))!;
    expect(row.titre, 'Interrogation 1');
    expect(row.brouillon, isFalse);
    expect(row.cadrePending, isFalse);
    final note = (await db.query('note_evaluation')).single;
    expect(note['points_obtenus'], 7.25);
    expect(note['motif_correction'], isNull);
    expect(await db.query('ref_journal_rule'), isEmpty);
    // Un brouillon reçu par la v1 redescend ; les notes, non.
    final meta = await db.query('sync_meta', orderBy: 'resource');
    expect([for (final m in meta) m['cursor']], [null, 'x']);
  });
}
