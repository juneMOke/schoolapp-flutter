import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v200 — le premier de la branche v2 : `enrollments.recorded_at`,
/// l'instant de la confirmation au guichet (TDB Inscriptions v2, contrat §1).
///
/// La table naît ici avec le DDL de la **v100**, jamais avec le schéma vivant :
/// c'est ce qui permet au dernier test de prouver qu'une base montée finit
/// identique à une base créée à neuf.
const String _enrollmentsV100 = '''
  CREATE TABLE enrollments (
    id TEXT PRIMARY KEY,
    student_id TEXT NOT NULL,
    enrollment_type TEXT NOT NULL,
    status TEXT NOT NULL,
    academic_year_id TEXT NOT NULL,
    school_level_id TEXT,
    school_level_group_id TEXT,
    enrollment_date TEXT NOT NULL,
    enrollment_code TEXT,
    annual_matriculation_number TEXT,
    source_ref TEXT,
    previous_school_name TEXT,
    previous_academic_year TEXT,
    previous_school_level_group TEXT,
    previous_school_level TEXT,
    previous_school_level_id TEXT,
    previous_rate REAL,
    previous_rank INTEGER,
    validated_previous_year INTEGER,
    former_student INTEGER NOT NULL DEFAULT 0,
    medical_notes TEXT,
    transfer_reason TEXT,
    cancellation_reason TEXT,
    emit_document INTEGER NOT NULL DEFAULT 1,
    review_note TEXT,
    sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
    sync_error TEXT,
    synced_at INTEGER,
    updated_at INTEGER NOT NULL DEFAULT 0
  )
''';

Future<Database> _openDb() => databaseFactoryFfi.openDatabase(
  inMemoryDatabasePath,
  options: OpenDatabaseOptions(singleInstance: false),
);

void main() {
  sqfliteFfiInit();

  late Database db;

  Future<List<String>> columnsOf(Database on, String table) async => [
    for (final row in await on.rawQuery('PRAGMA table_info($table)'))
      row['name'] as String,
  ];

  setUp(() async {
    db = await _openDb();
    await db.execute(_enrollmentsV100);
    await db.insert('enrollments', {
      'id': 'e-1',
      'student_id': 's-1',
      'enrollment_type': 'NEW_ENROLLMENT',
      'status': 'COMPLETED',
      'academic_year_id': 'ay-1',
      'enrollment_date': '2026-09-05',
      'sync_status': 'SYNCED',
    });
  });

  tearDown(() => db.close());

  test(
    'une inscription confirmée avant le palier garde une heure inconnue',
    () async {
      await migrateTenantDatabase(db, 100);

      final row = (await db.query('enrollments')).single;
      expect(row['recorded_at'], isNull, reason: 'aucune reprise');
      expect(
        row['enrollment_date'],
        '2026-09-05',
        reason: 'le reste ne bouge pas',
      );
    },
  );

  test('rejouable : la colonne n’est ajoutée qu’une fois', () async {
    await migrateTenantDatabase(db, 100);
    await migrateTenantDatabase(db, 100);

    final columns = await columnsOf(db, 'enrollments');
    expect(columns.where((c) => c == 'recorded_at'), hasLength(1));
  });

  test('une base sans inscriptions traverse le palier sans lever', () async {
    final bare = await _openDb();
    addTearDown(bare.close);

    await expectLater(migrateTenantDatabase(bare, 100), completes);
  });

  test('une base montée et une base créée à neuf ont la même table', () async {
    await migrateTenantDatabase(db, 100);
    final migrated = await columnsOf(db, 'enrollments');

    final fresh = await _openDb();
    addTearDown(fresh.close);
    final live = buildOfflineSchema().firstWhere(
      (t) => t.name == 'enrollments',
    );
    await fresh.execute(live.createTableSql);

    expect(migrated, await columnsOf(fresh, 'enrollments'));
  });
}
