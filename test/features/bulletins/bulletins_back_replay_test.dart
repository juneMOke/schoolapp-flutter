import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/features/bulletins/data/bulletins_wire.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_unite.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';
import 'package:school_app_flutter/features/resultats/data/models/periode_scolaire_model.dart';

/// Les réponses réelles du back (PR #262, base de dev, recette du
/// 2026-12-08), rejouées telles quelles dans le décodage du front.
Object? _fixture(String name) =>
    jsonDecode(File('test/fixtures/bulletins/$name').readAsStringSync());

void main() {
  test('liste d\'une étape : 8 bulletins, non classés sans rang', () {
    final list = BulletinsWire.bulletins(_fixture('liste_etape.json'));
    expect(list, hasLength(8));
    final first = list.first;
    expect(first.rang, 1);
    expect(first.numero, 'CPL-BU-2627-000001');
    expect(first.nom, 'BABIENE');
    expect(first.empreinte, hasLength(64));
    expect(first.scelleLe, isNotNull);
    expect(list.where((b) => b.rang == null), hasLength(4));
    expect(list.every((b) => b.editiqueDocumentId != null), isTrue);
  });

  test('tâche lancée : en cours, cible objet ignorée', () {
    final t = BulletinsWire.cloture(_fixture('tache_en_cours.json'));
    expect(t.id, '0eeeeb64-52a0-44cb-9940-a409c96b3ed6');
    expect(t.enCours, isTrue);
    expect(t.total, 8);
    expect(t.faits, 0);
  });

  test('tâche terminée : 8 émis, numéros dans l\'ordre', () {
    final t = BulletinsWire.cloture(_fixture('tache_terminee.json'));
    expect(t.statut, ClotureTaskStatut.terminee);
    expect(t.emis, 8);
    expect(t.faits, t.total);
    expect(t.numeros.first, 'CPL-BU-2627-000009');
    expect(t.numeros.last, 'CPL-BU-2627-000016');
    expect(t.erreurCode, isNull);
  });

  test('relance d\'une étape scellée : terminée, tout ignoré', () {
    final t = BulletinsWire.cloture(
      _fixture('tache_reprise_rien_a_faire.json'),
    );
    expect(t.statut, ClotureTaskStatut.terminee);
    expect(t.emis, 0);
    expect(t.ignores, 8);
    expect(t.numeros, isEmpty);
  });

  test('périodes : la clôture en cours d\'une étape est lue', () {
    // Instantané relevé pendant la clôture d'É2 (le corps a été affiché, puis
    // reconstitué sur la relecture d'après : seuls ces trois champs diffèrent).
    final periodes = (_fixture('periodes_cloture_en_cours.json')! as List)
        .map((p) => PeriodeScolaireModel.fromJson(p as Map<String, dynamic>))
        .map((m) => m.toEntity())
        .toList();
    final etapes = periodes.first.sousPeriodes;
    expect(etapes.first.clotureEnCours, isNull);
    final running = etapes[1].clotureEnCours!;
    expect(running.clotureId, '0eeeeb64-52a0-44cb-9940-a409c96b3ed6');
    expect(running.total, 8);
    expect(running.emis, 0);
  });

  test('422 étape précédente : le code fin est lu', () {
    final options = RequestOptions(path: '/');
    final failure = ApiErrorParser.validationFailure(
      Response(
        requestOptions: options,
        statusCode: 422,
        data: _fixture('erreur_etape_precedente.json'),
      ),
    );
    expect(failure, isA<ApiValidationFailure>());
    expect(failure.detailCode, 'STAGE_PREVIOUS_OPEN');
    expect(failure.serverMessage, contains('étape précédente'));
  });

  test('classe par période : P1, P2, Semestre 1… ; P1 à clôturer', () {
    final periodes = (_fixture('periodes_par_periode.json')! as List)
        .map((p) => PeriodeScolaireModel.fromJson(p as Map<String, dynamic>))
        .map((m) => m.toEntity())
        .toList();
    final unites = BulletinUnite.of(periodes);
    expect(unites.map((u) => u.libelle), [
      'Période 1',
      'Période 2',
      'Semestre 1',
      'Période 3',
      'Période 4',
      'Semestre 2',
    ]);
    expect(unites[2].kind, BulletinUniteKind.semestre);
    expect(unites[2].bulletinsScelles, 18);
    expect(unites.prochaine?.libelle, 'Période 1');
    expect(unites.first.cibleDe('c').toQuery().keys, contains('sousPeriodeId'));
  });
}
