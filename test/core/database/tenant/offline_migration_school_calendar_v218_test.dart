import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../offline/offline_full_test_db.dart';

/// Palier v218 — Agenda & Horaires v2 : les calendriers se re-tirent, les
/// gestes non envoyés ou refusés restent.
void main() {
  sqfliteFfiInit();

  test('le palier courant est au moins 218', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(218));
  });

  test(
    'efface les brouillons, garde publiés et gestes, vide les deux curseurs',
    () async {
      final db = await openFullOfflineDb();
      addTearDown(db.close);
      await db.insert('school_calendars', {
        'id': 'fantome',
        'school_id': 's',
        'year_label': '2027-2028',
        'status': 'DRAFT',
        'start_date': '2027-09-06',
        'end_date': '2028-07-07',
        'framework': 'AWAITED',
        'synced_at': 1,
      });
      await db.insert('school_calendars', {
        'id': 'publie',
        'school_id': 's',
        'year_label': '2026-2027',
        'status': 'PUBLISHED',
        'start_date': '2026-09-07',
        'end_date': '2027-07-09',
        'framework': 'INTEGRATED',
        'synced_at': 1,
      });
      await db.insert('school_calendar_events', {
        'id': 'A-publie',
        'school_id': 's',
        'calendar_id': 'publie',
        'nature': 'SCHOOL_LIFE',
        'title': 'Rentrée',
        'start_date': '2026-10-01',
        'end_date': '2026-10-01',
        'scope': 'SCHOOL',
        'client_updated_at': 1,
        'sync_status': 'SYNCED',
        'synced_at': 1,
      });
      for (final status in ['SYNCED', 'PENDING_SYNC', 'SYNC_ERROR']) {
        await db.insert('school_calendar_events', {
          'id': status,
          'school_id': 's',
          'calendar_id': 'fantome',
          'nature': 'SCHOOL_LIFE',
          'title': status,
          'start_date': '2027-10-01',
          'end_date': '2027-10-01',
          'scope': 'SCHOOL',
          'client_updated_at': 1,
          'sync_status': status,
          'synced_at': 1,
        });
      }
      for (final resource in [
        'calendar_calendars@s',
        'calendar_events@s',
        'calendar_framework@s',
      ]) {
        await db.insert('sync_meta', {'resource': resource, 'cursor': 'c'});
      }

      await migrateTenantDatabase(db, 217);

      // Le publié reste lisible hors ligne ; seuls les brouillons s'effacent.
      final kept = await db.query('school_calendars');
      expect([for (final c in kept) c['id']], ['publie']);
      final events = await db.query('school_calendar_events', orderBy: 'id');
      expect(
        [for (final e in events) e['id']],
        ['A-publie', 'PENDING_SYNC', 'SYNC_ERROR'],
      );
      final cursors = await db.query('sync_meta');
      expect(
        [for (final c in cursors) c['resource']],
        ['calendar_framework@s'],
      );
    },
  );

  test('sans les tables, le palier passe', () async {
    final db = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(db.close);
    await migrateTenantDatabase(db, 217);
  });
}
