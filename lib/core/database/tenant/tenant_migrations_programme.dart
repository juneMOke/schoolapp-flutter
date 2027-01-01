part of 'tenant_migrations.dart';

/// v61 — le programme de cours : trois tables neuves, puis les chapitres de
/// `ref_chapitre` recopiés en **ébauches**.
///
/// La recopie garde la modale de création d'évaluation garnie entre la mise à
/// jour et le premier flux des chapitres. Une ébauche est connue du serveur
/// (`server_known = 1`) mais jamais descendue (`server_updated_at` nul) : elle
/// se lit, se coche dans une évaluation, mais ne s'édite pas avant que le
/// flux l'ait remplacée par la fiche entière.
///
/// `ref_chapitre` est partitionnée par compte (`owner_uid`) : un même chapitre
/// peut y figurer deux fois, d'où `INSERT OR IGNORE`. Garde de table, même
/// raison qu'à la v53 : une base qui n'a jamais porté le référentiel de notes
/// traverse le palier sans lever.
Future<void> _courseProgramme(DatabaseExecutor db) async {
  await _createTables(db, courseProgrammeTables);
  final ref = await db.rawQuery('PRAGMA table_info(ref_chapitre)');
  if (ref.isEmpty) return;
  await db.execute('''
    INSERT OR IGNORE INTO chapitre
      (id, cours_id, ordre, titre, server_known, sync_status, updated_at)
    SELECT id, cours_id, ordre, titre, 1, 'SYNCED', 0 FROM ref_chapitre
  ''');
}

/// v222 — renvoie le contenu des chapitres et les ressources que le serveur
/// refusait.
///
/// Il lisait leurs types en majuscules, la tablette les envoie en minuscules :
/// tout chapitre rédigé et toute ressource jointe finissaient en 400, « à
/// corriger ». Le serveur accepte désormais les deux ; ces écritures repartent
/// sans que l'enseignant ait à les refaire. Les séances du journal refusées
/// parce que leur chapitre l'était repartent avec elles.
///
/// Un refus d'une autre cause est rejoué une fois et refusé de nouveau : rien
/// n'est perdu. Un fichier disparu du poste (`LOCAL_BYTES_LOST`) reste refusé.
Future<void> _resendRefusedProgramme(DatabaseExecutor db) async {
  final tables = {
    for (final row in await db.query('sqlite_master', columns: ['name']))
      row['name'],
  };
  if (!tables.contains('outbox')) return;

  Future<void> resend(Object? entryId, String table, String rowId) async {
    final rows = await db.update(
      table,
      {'sync_status': 'PENDING_SYNC', 'sync_error_code': null},
      where:
          "id = ? AND sync_status = 'SYNC_ERROR' "
          "AND COALESCE(sync_error_code, '') <> 'LOCAL_BYTES_LOST'",
      whereArgs: [rowId],
    );
    if (rows == 0) return;
    await db.update(
      'outbox',
      {
        'status': 'PENDING',
        'attempts': 0,
        'next_attempt_at': 0,
        'last_error': null,
      },
      where: 'id = ?',
      whereArgs: [entryId],
    );
  }

  final refused = await db.query(
    'outbox',
    columns: ['id', 'aggregate_type', 'payload'],
    where:
        "status = 'SYNC_ERROR' "
        "AND aggregate_type IN ('CHAPITRE', 'CHAPITRE_RESSOURCE')",
  );
  for (final entry in refused) {
    final payload = _jsonObject(entry['payload']);
    if (payload == null || payload['op'] != 'save') continue;
    final String table;
    final Object? rowId;
    if (entry['aggregate_type'] == 'CHAPITRE') {
      final fiche = payload['fiche'];
      final blocs = fiche is Map ? fiche['blocs'] : null;
      if (blocs is! List || blocs.isEmpty) continue;
      table = 'chapitre';
      rowId = payload['chapitreId'];
    } else {
      final ressource = payload['ressource'];
      table = 'chapitre_ressource';
      rowId = ressource is Map ? ressource['id'] : null;
    }
    if (rowId is! String || !tables.contains(table)) continue;
    await resend(entry['id'], table, rowId);
  }

  if (!tables.contains('journal_seance')) return;
  final seances = await db.query(
    'journal_seance',
    columns: ['id'],
    where: "sync_status = 'SYNC_ERROR' AND sync_error_code = ?",
    whereArgs: ['CHAPITRE_REJECTED'],
  );
  for (final seance in seances) {
    final id = seance['id'] as String;
    await resend('JOURNAL_ENTRY:$id', 'journal_seance', id);
  }
}

/// v223 — les programmes par matière de l'enseignant, et la leçon d'une
/// séance. Une version antérieure a pu recevoir une séance sans lire sa
/// leçon : le journal oublie ses curseurs et se re-tire en entier. Une saisie
/// en attente n'est pas touchée, la descente ne la remplace que par plus
/// récente qu'elle.
Future<void> _teacherProgrammes(DatabaseExecutor db) async {
  await _createTables(db, teacherProgrammeTables);
  await _addColumnIfTable(db, 'journal_seance', 'lecon_id');
  await _addColumnIfTable(
    db,
    'journal_seance',
    'lecon_terminee',
    type: 'INTEGER NOT NULL DEFAULT 0',
  );
  final hasMeta = await db.rawQuery(
    "SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'sync_meta'",
  );
  if (hasMeta.isEmpty) return;
  await db.execute(
    'UPDATE sync_meta SET cursor = NULL '
    "WHERE resource LIKE 'academics\\_journal%' ESCAPE '\\'",
  );
}

Map<String, dynamic>? _jsonObject(Object? raw) {
  if (raw is! String) return null;
  try {
    final json = jsonDecode(raw);
    return json is Map<String, dynamic> ? json : null;
  } on FormatException {
    return null;
  }
}
