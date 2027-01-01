import 'dart:convert';

import 'package:school_app_flutter/core/offline/lww_clock.dart';
import 'package:school_app_flutter/core/offline/owner_scope.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Les tables des programmes de l'enseignant, nommées une fois.
abstract final class TeacherProgrammeTables {
  static const String programme = 'programme_matiere';
  static const String chapitre = 'programme_chapitre';
  static const String suivi = 'lecon_suivi';
  static const String preparation = 'chapitre_preparation';
  static const String version = 'lecon_version';
  static const String atteint = 'objectif_atteint';
}

/// Range les descentes des programmes **sans jamais écraser une écriture
/// locale plus récente**.
class TeacherProgrammePullWriter {
  final Database _db;

  const TeacherProgrammePullWriter(this._db);

  /// Remplace les programmes de [ownerUid] par [bundle], demandé à
  /// [requestedAtMs]. Restent en place :
  /// - un chapitre qui attend son envoi, ou refusé : seul son rang suit le
  ///   serveur, sauf si celui-ci en détient une version plus récente ;
  /// - un chapitre dont la suppression attend ;
  /// - une ligne écrite **après** le départ de la demande (un accusé arrivé
  ///   pendant le vol) : la réponse ne la connaît pas encore.
  Future<int> replaceProgrammes(
    TeacherProgrammesDto bundle, {
    required String? ownerUid,
    required int requestedAtMs,
    required int nowMs,
  }) {
    final owner = ownerKey(ownerUid);
    return _db.transaction((txn) async {
      await txn.delete(
        TeacherProgrammeTables.programme,
        where: 'owner_uid = ?',
        whereArgs: [owner],
      );
      await txn.delete(
        TeacherProgrammeTables.chapitre,
        where:
            'owner_uid = ? AND sync_status = ? AND deleted_at IS NULL '
            'AND updated_at < ?',
        whereArgs: [owner, SyncState.synced.dbValue, requestedAtMs],
      );
      final kept = {
        for (final row in await txn.query(
          TeacherProgrammeTables.chapitre,
          where: 'owner_uid = ?',
          whereArgs: [owner],
        ))
          row['id'] as String: row,
      };
      var written = 0;
      for (final p in bundle.programmes) {
        await txn.insert(
          TeacherProgrammeTables.programme,
          {
            'id': p.id,
            'owner_uid': owner,
            'matiere': p.matiere,
            'school_level_id': p.schoolLevelId,
            'academic_year_id': p.academicYearId,
            'sous_branches_json': jsonEncode(p.sousBranches),
            'cours_ids_json': jsonEncode(p.coursIds),
            'changement_json': switch (p.dernierChangement) {
              final c? => jsonEncode(c),
              null => null,
            },
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        written++;
        for (final c in p.chapitres) {
          if (await _applyChapitre(txn, c, p.id, owner, kept[c.id], nowMs)) {
            written++;
          }
        }
      }
      return written;
    });
  }

  Future<bool> _applyChapitre(
    DatabaseExecutor txn,
    ProgrammeChapitreDto dto,
    String programmeId,
    String owner,
    Map<String, Object?>? local,
    int nowMs,
  ) async {
    if (local != null) {
      final waiting =
          local['deleted_at'] != null ||
          local['sync_status'] == SyncState.synced.dbValue ||
          !isNewerClock(dto.clientUpdatedAt, local['client_updated_at']);
      if (waiting) {
        await txn.update(
          TeacherProgrammeTables.chapitre,
          {'ordre': dto.ordre, 'server_known': 1},
          where: 'id = ? AND owner_uid = ?',
          whereArgs: [dto.id, owner],
        );
        return false;
      }
    }
    await txn.insert(
      TeacherProgrammeTables.chapitre,
      {
        'id': dto.id,
        'owner_uid': owner,
        ...chapitreColumns(dto, programmeId: programmeId, nowMs: nowMs),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return true;
  }

  /// Le chapitre [dto] du serveur, synchronisé, sans ses colonnes d'identité.
  static Map<String, Object?> chapitreColumns(
    ProgrammeChapitreDto dto, {
    required String programmeId,
    required int nowMs,
  }) => {
    'programme_id': programmeId,
    'ligne_bareme_id': dto.ligneBaremeId,
    'ordre': dto.ordre,
    'titre': dto.titre,
    'sous_periode_id': dto.sousPeriodeId,
    'de_l_ecole': dto.deLEcole ? 1 : 0,
    'auteur_id': dto.auteurId,
    'auteur_nom': dto.auteurNom,
    'exemplaires_json': jsonEncode(dto.exemplaires),
    'lecons_json': jsonEncode(dto.lecons),
    'client_updated_at': dto.clientUpdatedAt,
    'server_known': 1,
    'sync_status': SyncState.synced.dbValue,
    'sync_error_code': null,
    'deleted_at': null,
    'updated_at': nowMs,
  };

  /// Les suivis d'un cours. Deux horloges : la réponse de la direction
  /// s'applique toujours, la marque de l'enseignant seulement si la nôtre
  /// n'attend pas ou si celle du serveur est plus récente.
  Future<int> applySuivis(List<LeconSuiviDto> suivis, {required int nowMs}) =>
      _db.transaction((txn) async {
        for (final dto in suivis) {
          final local = (await txn.query(
            TeacherProgrammeTables.suivi,
            where: 'id = ?',
            whereArgs: [dto.id],
          )).firstOrNull;
          final direction = {
            'faite_avant_v2': dto.faiteAvantV2 ? 1 : 0,
            'decision': dto.decision,
            'decision_message': dto.decisionMessage,
            'decision_par': dto.decisionPar,
            'decision_le': dto.decisionLe,
            'server_updated_at': dto.serverUpdatedAt,
          };
          if (_localWins(local, dto.clientUpdatedAt)) {
            await txn.update(
              TeacherProgrammeTables.suivi,
              direction,
              where: 'id = ?',
              whereArgs: [dto.id],
            );
            continue;
          }
          await txn.insert(
            TeacherProgrammeTables.suivi,
            {
              'id': dto.id,
              'cours_id': dto.coursId,
              'lecon_id': dto.leconId,
              'non_traitee': dto.nonTraitee ? 1 : 0,
              'motif': dto.motif,
              'marquee_le': dto.marqueeLe,
              ...direction,
              ..._synced(dto.clientUpdatedAt, nowMs),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
        return suivis.length;
      });

  Future<int> applyAtteints(
    List<ObjectifAtteintDto> atteints, {
    required int nowMs,
  }) => _db.transaction((txn) async {
    var written = 0;
    for (final dto in atteints) {
      final local = (await txn.query(
        TeacherProgrammeTables.atteint,
        where: 'id = ?',
        whereArgs: [dto.id],
      )).firstOrNull;
      if (_localWins(local, dto.clientUpdatedAt)) continue;
      await txn.insert(
        TeacherProgrammeTables.atteint,
        {
          'id': dto.id,
          'cours_id': dto.coursId,
          'chapitre_id': dto.chapitreId,
          'objectif_id': dto.objectifId,
          'atteint': dto.atteint ? 1 : 0,
          'server_updated_at': dto.serverUpdatedAt,
          ..._synced(dto.clientUpdatedAt, nowMs),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      written++;
    }
    return written;
  });

  Future<int> applyPreparations(
    List<PreparationDto> preparations, {
    required String? ownerUid,
    required int nowMs,
  }) => _applyOwned(
    TeacherProgrammeTables.preparation,
    keyColumn: 'chapitre_id',
    ownerUid: ownerUid,
    nowMs: nowMs,
    rows: [
      for (final p in preparations)
        (
          key: p.chapitreId,
          clock: p.clientUpdatedAt,
          serverUpdatedAt: p.serverUpdatedAt,
          columns: {
            'objectifs_json': jsonEncode(p.objectifs),
            'strategies_json': jsonEncode(p.strategies),
          },
        ),
    ],
  );

  Future<int> applyVersions(
    List<LeconVersionDto> versions, {
    required String? ownerUid,
    required int nowMs,
  }) => _applyOwned(
    TeacherProgrammeTables.version,
    keyColumn: 'lecon_id',
    ownerUid: ownerUid,
    nowMs: nowMs,
    rows: [
      for (final v in versions)
        (
          key: v.leconId,
          clock: v.clientUpdatedAt,
          serverUpdatedAt: v.serverUpdatedAt,
          columns: {'blocs_json': jsonEncode(v.blocs)},
        ),
    ],
  );

  Future<int> _applyOwned(
    String table, {
    required String keyColumn,
    required String? ownerUid,
    required int nowMs,
    required List<
      ({
        String key,
        String? clock,
        String? serverUpdatedAt,
        Map<String, Object?> columns,
      })
    >
    rows,
  }) {
    final owner = ownerKey(ownerUid);
    return _db.transaction((txn) async {
      var written = 0;
      for (final row in rows) {
        final local = (await txn.query(
          table,
          where: '$keyColumn = ? AND owner_uid = ?',
          whereArgs: [row.key, owner],
        )).firstOrNull;
        if (_localWins(local, row.clock)) continue;
        await txn.insert(table, {
          keyColumn: row.key,
          'owner_uid': owner,
          ...row.columns,
          'server_updated_at': row.serverUpdatedAt,
          ..._synced(row.clock, nowMs),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        written++;
      }
      return written;
    });
  }

  /// La ligne locale attend (ou a été refusée) et n'est pas plus ancienne.
  static bool _localWins(Map<String, Object?>? local, String? serverClock) =>
      local != null &&
      local['sync_status'] != SyncState.synced.dbValue &&
      !isNewerClock(serverClock, local['client_updated_at']);

  static Map<String, Object?> _synced(String? clock, int nowMs) => {
    'client_updated_at': clock,
    'sync_status': SyncState.synced.dbValue,
    'sync_error_code': null,
    'updated_at': nowMs,
  };
}
