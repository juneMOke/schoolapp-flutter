import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/database/offline_schema.dart';
import 'package:school_app_flutter/core/database/schema/class_journal_schema.dart';
import 'package:school_app_flutter/core/database/schema/course_programme_schema.dart';
import 'package:school_app_flutter/core/database/tenant/tenant_migrations.dart';
import 'package:school_app_flutter/features/class_journal/data/local/journal_outbox.dart';
import 'package:school_app_flutter/features/course_programme/data/local/programme_outbox.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/chapitre_dto.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/push/chapitre_child_push.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/push/chapitre_fiche_push.dart';
import 'package:school_app_flutter/features/course_programme/data/sync/push/programme_push_op.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_bloc.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/chapitre_enums.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Palier v222 — les chapitres rédigés et les ressources refusés à cause de la
/// casse de leurs types repartent sans l'enseignant.
void main() {
  sqfliteFfiInit();
  late Database db;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    for (final table in [
      outboxTable,
      ...courseProgrammeTables,
      ...classJournalTables,
    ]) {
      await db.execute(table.createTableSql);
    }
  });
  tearDown(() => db.close());

  Future<void> refuse(String id, String type, Map<String, Object?> payload) =>
      db.insert('outbox', {
        'id': id,
        'aggregate_type': type,
        'aggregate_id': 'a',
        'operation': 'UPSERT',
        'payload': jsonEncode(payload),
        'status': 'SYNC_ERROR',
        'attempts': 1,
        'created_at': 7,
        'last_error': 'HTTP 400',
      });

  Future<void> chapitre(
    String id, {
    bool blocs = true,
    String status = 'SYNC_ERROR',
  }) async {
    await db.insert('chapitre', {
      'id': id,
      'cours_id': 'c',
      'titre': 'Fractions',
      'client_updated_at': '2026-11-01T08:00:00.000Z',
      'sync_status': status,
      'sync_error_code': status == 'SYNC_ERROR' ? 'HTTP_400' : null,
      'updated_at': 1,
    });
    await refuse(
      ProgrammeOutbox.chapitreEntry(id),
      ProgrammeOutbox.chapitreType,
      ChapitreFichePayload.save(
        Chapitre(
          id: id,
          coursId: 'c',
          ordre: 0,
          titre: 'Fractions',
          blocs: [
            if (blocs)
              const ChapitreBloc(
                id: 'b',
                type: ChapitreBlocType.titre,
                texte: 'Situation',
              ),
          ],
        ),
      ).toJson(),
    );
  }

  Future<void> ressource(String id, String code) async {
    await db.insert('chapitre_ressource', {
      'id': id,
      'chapitre_id': 'redige',
      'cours_id': 'c',
      'type': 'document',
      'nom': 'Fiche',
      'sync_status': 'SYNC_ERROR',
      'sync_error_code': code,
      'updated_at': 1,
    });
    await refuse(
      ProgrammeOutbox.ressourceEntry(id),
      ProgrammeOutbox.ressourceType,
      ChapitreRessourcePayload(
        op: ProgrammePushOp.save,
        chapitreId: 'redige',
        ressource: ChapitreRessourceDto(id: id, type: 'document', nom: 'Fiche'),
      ).toJson(),
    );
  }

  Future<void> seance(String id, String code) async {
    await db.insert('journal_seance', {
      'id': id,
      'cours_id': 'c',
      'date_seance': '2026-11-02',
      'time_slot_id': id,
      'chapitre_id': 'redige',
      'sync_status': 'SYNC_ERROR',
      'sync_error_code': code,
      'updated_at': 1,
    });
    await refuse(JournalOutbox.entry(id), JournalOutbox.type, const {});
  }

  Future<Map<String, Object?>> states(String table) async => {
    for (final row in await db.query(table))
      row['id'] as String: row[table == 'outbox' ? 'status' : 'sync_status'],
  };

  test('le palier courant est au moins 220', () {
    expect(AppConstants.offlineDbSchemaVersion, greaterThanOrEqualTo(222));
  });

  test(
    'renvoie ce que la casse avait fait refuser, et rien d\'autre',
    () async {
      await chapitre('redige');
      await chapitre('sans-contenu', blocs: false);
      await chapitre('remplace', status: 'SYNCED');
      await ressource('fiche', 'HTTP_400');
      await ressource('perdue', 'LOCAL_BYTES_LOST');
      await seance('suit', 'CHAPITRE_REJECTED');
      await seance('autre', 'HTTP_422');

      await migrateTenantDatabase(db, 221);
      await migrateTenantDatabase(db, 221);

      expect(await states('chapitre'), {
        'redige': 'PENDING_SYNC',
        'sans-contenu': 'SYNC_ERROR',
        'remplace': 'SYNCED',
      });
      expect(await states('chapitre_ressource'), {
        'fiche': 'PENDING_SYNC',
        'perdue': 'SYNC_ERROR',
      });
      expect(await states('journal_seance'), {
        'suit': 'PENDING_SYNC',
        'autre': 'SYNC_ERROR',
      });
      expect(await states('outbox'), {
        ProgrammeOutbox.chapitreEntry('redige'): 'PENDING',
        ProgrammeOutbox.chapitreEntry('sans-contenu'): 'SYNC_ERROR',
        ProgrammeOutbox.chapitreEntry('remplace'): 'SYNC_ERROR',
        ProgrammeOutbox.ressourceEntry('fiche'): 'PENDING',
        ProgrammeOutbox.ressourceEntry('perdue'): 'SYNC_ERROR',
        JournalOutbox.entry('suit'): 'PENDING',
        JournalOutbox.entry('autre'): 'SYNC_ERROR',
      });
      final sent = (await db.query(
        'outbox',
        where: 'id = ?',
        whereArgs: [ProgrammeOutbox.chapitreEntry('redige')],
      )).single;
      expect(sent['attempts'], 0);
      expect(sent['last_error'], isNull);
      final row = (await db.query(
        'chapitre',
        where: 'id = ?',
        whereArgs: ['redige'],
      )).single;
      expect(row['sync_error_code'], isNull);
      // L'accusé compare cette horloge : elle ne bouge pas.
      expect(row['client_updated_at'], '2026-11-01T08:00:00.000Z');
    },
  );

  test('une base sans programme traverse le palier', () async {
    final bare = await databaseFactoryFfi.openDatabase(
      inMemoryDatabasePath,
      options: OpenDatabaseOptions(singleInstance: false),
    );
    addTearDown(bare.close);
    await migrateTenantDatabase(bare, 219);
  });
}
