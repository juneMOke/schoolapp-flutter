import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v216 de l'APPAREIL — un compte, plusieurs écoles.
void main() {
  sqfliteFfiInit();

  late Database db;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    await db.execute(
      'CREATE TABLE auth_local_user (user_id TEXT PRIMARY KEY, '
      'role TEXT NOT NULL, school_id TEXT NOT NULL, permissions TEXT, '
      'last_server_seen_at INTEGER NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE auth_local_session (id INTEGER PRIMARY KEY, '
      'user_id TEXT NOT NULL)',
    );
    await db.insert('auth_local_user', {
      'user_id': 'u1',
      'role': 'DIRECTOR',
      'school_id': 'A',
      'permissions': '["x"]',
      'last_server_seen_at': 7,
    });
    await db.insert('auth_local_user', {
      'user_id': 'u2',
      'role': 'TEACHER',
      'school_id': 'B',
      'last_server_seen_at': 8,
    });
  });
  tearDown(() => db.close());

  test('chaque compte reçoit la ligne de son école ; des droits jamais '
      'renseignés le restent', () async {
    await db.insert('auth_local_session', {'id': 1, 'user_id': 'u2'});
    await migrateDeviceDatabase(db, 214, newVersion: 216);

    final rows = await db.query('auth_local_membership', orderBy: 'user_id');
    expect(rows.map((r) => (r['user_id'], r['school_id'], r['role'])), [
      ('u1', 'A', 'DIRECTOR'),
      ('u2', 'B', 'TEACHER'),
    ]);
    expect(rows.first['permissions'], '["x"]');
    expect(rows.last['permissions'], isNull);
    final session = (await db.query('auth_local_session')).single;
    expect((session['user_id'], session['school_id']), ('u2', 'B'));
  });

  test('sans session ouverte, et rejouée : rien ne se perd', () async {
    await migrateDeviceDatabase(db, 214, newVersion: 216);
    await db.update('auth_local_membership', {
      'role': 'PREFECT',
    }, where: "user_id = 'u1'");
    await migrateDeviceDatabase(db, 214, newVersion: 216);

    expect(await db.query('auth_local_session'), isEmpty);
    expect(await db.query('auth_local_membership'), hasLength(2));
    expect(
      (await db.query(
        'auth_local_membership',
        where: "user_id = 'u1'",
      )).single['role'],
      'PREFECT',
    );
  });
}
