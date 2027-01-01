import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/database/schema/teacher_programme_schema.dart';
import 'package:school_app_flutter/features/teacher_courses/data/local/teacher_programme_pull_writer.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_dto.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  late Database db;
  late TeacherProgrammePullWriter writer;

  setUp(() async {
    db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);
    for (final table in teacherProgrammeTables) {
      await db.execute(table.createTableSql);
    }
    writer = TeacherProgrammePullWriter(db);
  });
  tearDown(() => db.close());

  Map<String, Object?> chapitre(
    String id, {
    String titre = 'Fractions',
    int ordre = 1,
    String? horloge,
  }) => {
    'id': id,
    'ligneBaremeId': 'alg',
    'ordre': ordre,
    'titre': titre,
    'sousPeriodeId': 'p1',
    'origine': horloge == null ? 'ECOLE' : 'ENSEIGNANT',
    'auteur': null,
    'clientUpdatedAt': horloge,
    'exemplaires': [
      {'coursId': '7a', 'chapitreId': '$id-7a'},
    ],
    'lecons': [
      {'id': '$id-l2', 'ordre': 2, 'titre': 'Deux'},
      {'id': '$id-l1', 'ordre': 1, 'titre': 'Un', 'code': 'MM1.1'},
    ],
  };

  TeacherProgrammesDto bundle(List<Map<String, Object?>> chapitres) =>
      TeacherProgrammesDto.fromJson({
        'programmes': [
          {
            'id': 'prog',
            'matiere': 'Mathématiques',
            'schoolLevelId': 'n7',
            'academicYearId': 'an',
            'sousBranches': [
              {'ligneBaremeId': 'alg', 'nom': 'Algèbre'},
            ],
            'coursIds': ['7a'],
            'dernierChangement': null,
            'chapitres': chapitres,
          },
        ],
      });

  Future<void> pull(
    List<Map<String, Object?>> chapitres, {
    String owner = 'u1',
    int at = 1000,
  }) => writer.replaceProgrammes(
    bundle(chapitres),
    ownerUid: owner,
    requestedAtMs: at,
    nowMs: at + 10,
  );

  Future<Map<String, Map<String, Object?>>> rows([String owner = 'u1']) async =>
      {
        for (final r in await db.query(
          'programme_chapitre',
          where: 'owner_uid = ?',
          whereArgs: [owner],
        ))
          r['id'] as String: r,
      };

  Future<void> setRow(String id, Map<String, Object?> values) =>
      db.update('programme_chapitre', values, where: 'id = ?', whereArgs: [id]);

  test('remplace tout, leçons dans leur ordre', () async {
    await pull([chapitre('a'), chapitre('b', ordre: 2)]);
    await pull([chapitre('b', ordre: 1)], at: 2000);
    final kept = await rows();
    expect(kept.keys, ['b']);
    final lecons = jsonDecode(kept['b']!['lecons_json']! as String) as List;
    expect([for (final l in lecons) (l as Map)['titre']], ['Un', 'Deux']);
  });

  test('un compte ne touche pas les programmes de l\'autre', () async {
    await pull([chapitre('a')]);
    await pull([], owner: 'u2', at: 2000);
    expect((await rows()).keys, ['a']);
    expect(await rows('u2'), isEmpty);
  });

  test('un chapitre en attente garde sa saisie et prend son rang', () async {
    await pull([chapitre('a', horloge: '2027-01-01T08:00:00Z')]);
    await setRow('a', {
      'titre': 'Mon titre',
      'sync_status': 'PENDING_SYNC',
      'client_updated_at': '2027-01-02T08:00:00Z',
    });
    await pull([
      chapitre('a', ordre: 5, horloge: '2027-01-01T08:00:00Z'),
    ], at: 2000);
    final row = (await rows())['a']!;
    expect(row['titre'], 'Mon titre');
    expect(row['ordre'], 5);
    expect(row['sync_status'], 'PENDING_SYNC');
  });

  test('une version serveur plus récente remplace la saisie', () async {
    await pull([chapitre('a', horloge: '2027-01-01T08:00:00Z')]);
    await setRow('a', {
      'titre': 'Mon titre',
      'sync_status': 'PENDING_SYNC',
      'client_updated_at': '2027-01-02T08:00:00Z',
    });
    await pull([
      chapitre('a', titre: 'Autre poste', horloge: '2027-01-03T08:00:00Z'),
    ], at: 2000);
    expect((await rows())['a']!['titre'], 'Autre poste');
  });

  test('un chapitre créé ici, absent de la réponse, reste', () async {
    await pull([chapitre('a')]);
    await setRow('a', {'sync_status': 'PENDING_SYNC', 'server_known': 0});
    await pull([], at: 2000);
    expect((await rows()).keys, ['a']);
  });

  test('un accusé arrivé pendant le vol n\'est pas effacé', () async {
    await pull([chapitre('a')]);
    await setRow('a', {'updated_at': 2500});
    await pull([], at: 2000);
    expect((await rows()).keys, ['a']);
    // La descente suivante, partie après lui, fait foi.
    await pull([], at: 3000);
    expect(await rows(), isEmpty);
  });

  test('une réponse illisible ne vide rien', () async {
    await pull([chapitre('a')]);
    expect(
      () => TeacherProgrammesDto.fromJson({'message': 'x'}),
      throwsFormatException,
    );
    expect((await rows()).keys, ['a']);
  });

  group('suivi', () {
    Map<String, Object?> suivi({String? horloge, String? decision}) => {
      'id': 's',
      'coursId': '7a',
      'leconId': 'l',
      'faiteAvantV2': false,
      'nonTraitee': true,
      'motif': 'Serveur',
      'clientUpdatedAt': horloge,
      'decision': decision,
    };

    test(
      'la réponse de la direction passe, la marque en attente reste',
      () async {
        await writer.applySuivis([
          LeconSuiviDto.tryParse(suivi(horloge: '2027-01-01T08:00:00Z'))!,
        ], nowMs: 1);
        await db.update('lecon_suivi', {
          'motif': 'Le mien',
          'sync_status': 'PENDING_SYNC',
          'client_updated_at': '2027-01-02T08:00:00Z',
        });
        await writer.applySuivis([
          LeconSuiviDto.tryParse(
            suivi(
              horloge: '2027-01-01T08:00:00Z',
              decision: 'REPRISE_DEMANDEE',
            ),
          )!,
        ], nowMs: 2);
        final row = (await db.query('lecon_suivi')).single;
        expect(row['motif'], 'Le mien');
        expect(row['decision'], 'REPRISE_DEMANDEE');
        expect(row['sync_status'], 'PENDING_SYNC');
      },
    );
  });
}
