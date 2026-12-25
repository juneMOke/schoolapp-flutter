import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

typedef _Json = Map<String, dynamic>;

/// Les vecteurs partagés du back (`results-common-rules-vectors.json`), joués
/// pour ce que l'écran affiche : l'état d'une case, le total d'une étape
/// ouverte, et l'étape qui se choisit. Le scellement, la fenêtre de clôture,
/// l'étape par défaut et le dernier écrit restent au serveur.
void main() {
  final json =
      jsonDecode(
            File(
              'test/fixtures/academics/results-common-rules-vectors.json',
            ).readAsStringSync(),
          )
          as _Json;
  List<_Json> list(Object? raw) => (raw! as List).cast<_Json>();

  group('états et totaux, étape ouverte', () {
    final cases = list(json['classes']);
    test('les vecteurs sont là', () => expect(cases, isNotEmpty));

    for (final c in cases) {
      test('${c['id']} : ${c['description']}', () {
        final classe = _classe(c);
        final year = yearColumns(classe);
        final cells = _cells(c);
        final cible = c['cible'] as _Json;
        final sousPeriode = cible['sousPeriode'] as String?;
        final columns = [
          for (final column in year)
            if (sousPeriode == null
                ? column.periodeId == cible['periode']
                : column.id == sousPeriode ||
                      column.sousPeriodeId == sousPeriode)
              column,
        ];
        final expected = c['attendu'] as _Json;

        for (final e in list(expected['etats'])) {
          // Une absence justifiée « vide » est une règle de scellement (école
          // non activée, ou étape scellée avant) : le serveur seul la tranche.
          if (e['etat'] == 'VIDE' && _justified(c, e)) continue;
          expect(
            _etat(classe, year, cells, e),
            e['etat'],
            reason: '${e['eleve']} ${e['cours']} ${e['colonne']}',
          );
        }

        const calculator = CoteCalculator();
        for (final MapEntry(key: eleve, value: total)
            in (expected['ouverte'] as _Json).entries) {
          final calc = calculator.calcEleve(
            studentId: eleve,
            cours: classe.allCours,
            columns: columns,
            cells: cells,
          );
          if (total == null) {
            expect(calc.maxFilled, 0, reason: eleve);
            expect(calculator.rank({eleve: calc}).rangs, isEmpty);
            continue;
          }
          final t = total as _Json;
          expect(calc.total, _centis(t['obtenu']), reason: eleve);
          expect(calc.maxFilled, _centis(t['max']), reason: eleve);
        }
      });
    }
  });

  group('statut et étape à choisir', () {
    for (final c in list(json['saisissable'])) {
      test('${c['id']} : ${c['description']}', () {
        final expected = (c['attendu'] as _Json).cast<String, _Json>();
        final board = CoteStepBoard.of(
          classe: _calendrier(c, expected),
          year: yearColumns(_calendrier(c, expected)),
          eleves: const [
            CoteEleve(studentId: 'A', lastName: 'A', firstName: 'A'),
          ],
          cours: const [_plainCours],
          cells: const CoteCellTable.empty(),
        );

        expect(board.steps.map((s) => s.id), expected.keys.map(_id));
        for (final MapEntry(key: colonne, value: attendu) in expected.entries) {
          final step = board.stepOf(_id(colonne))!;
          expect(step.status, switch (attendu['statut']) {
            'CLOTUREE' => CoteStepStatus.closed,
            'EN_COURS' => CoteStepStatus.open,
            _ => CoteStepStatus.upcoming,
          }, reason: colonne);
          expect(step.writable, attendu['saisissable'], reason: colonne);
        }
      });
    }
  });
}

const _plainCours = CoteCours(
  coursId: 'FR',
  branche: 'Français',
  maxJournalier: 20,
  maxExamen: 40,
);

int _centis(Object? points) => ((points! as num) * 100).round();

/// « EX:T1 » désigne l'examen, que l'app range sous l'id de sa période.
String _id(String colonne) =>
    colonne.startsWith('EX:') ? colonne.substring(3) : colonne;

CoteClasse _classe(_Json c) {
  final cours = (c['cours'] as List).cast<_Json>();
  final sansExamen = (c['sansExamen'] as List).cast<_Json>();
  final evalEtape = cours.any((x) => x['maxEvalSousPeriode'] != null);
  return CoteClasse(
    classroomId: 'c',
    decoupage: Decoupage.trimestre,
    unite: c['parEtape'] as bool ? UniteBulletin.etape : UniteBulletin.periode,
    periodes: [
      for (final (i, p) in (c['calendrier'] as List).cast<_Json>().indexed)
        CotePeriode(
          id: p['id'] as String,
          ordre: i + 1,
          libelle: p['id'] as String,
          courant: i == 0,
          locked: false,
          sousPeriodes: [
            for (final (j, sp) in (p['sousPeriodes'] as List).indexed)
              CoteSousPeriode(
                id: sp as String,
                ordre: j + 1,
                locked: false,
                evaluation: evalEtape
                    ? CoteEvalEtape(id: 'EVAL:$sp', locked: false)
                    : null,
              ),
          ],
        ),
    ],
    rubriques: [
      CoteRubrique(
        id: 'r',
        cours: [
          for (final x in cours)
            CoteCours(
              coursId: x['id'] as String,
              branche: x['libelle'] as String,
              maxJournalier: x['maxJournalier'] as int,
              maxExamen: x['maxExamen'] as int,
              maxEvalSousPeriode: x['maxEvalSousPeriode'] as int? ?? 0,
              sansExamen: {
                for (final s in sansExamen)
                  if (s['cours'] == x['id']) s['periode'] as String,
              },
            ),
        ],
      ),
    ],
    eleves: [
      for (final e in c['eleves'] as List)
        CoteEleve(studentId: e as String, lastName: e, firstName: e),
    ],
  );
}

CoteCellKey _key(_Json raw) {
  final colonne = raw['colonne'] as String;
  return CoteCellKey(
    studentId: raw['eleve'] as String,
    coursId: raw['cours'] as String,
    colonneId: _id(colonne),
    nature: colonne.startsWith('EX:')
        ? CoteNature.examen
        : colonne.startsWith('EVAL:')
        ? CoteNature.evalEtape
        : CoteNature.sousPeriode,
  );
}

/// Les cases telles que le chargement les sert : la cote, et ce que le serveur
/// a tiré des évaluations (`calculee`, `statutCalcule`).
CoteCellTable _cells(_Json c) {
  final notes = <CoteCellKey, List<String>>{};
  for (final n in (c['notes'] as List).cast<_Json>()) {
    (notes[_key(n)] ??= []).add(n['statut'] as String);
  }
  final cotes = {
    for (final x in (c['cotes'] as List).cast<_Json>()) _key(x): x,
  };
  return CoteCellTable.of([
    for (final key in {...notes.keys, ...cotes.keys})
      CoteCell(
        key: key,
        serverCote: (cotes[key]?['valeur'] as num?)?.toDouble(),
        serverStatut: CoteStatut.tryParse(cotes[key]?['statut']),
        calculee: switch (notes[key]) {
          final n? when n.contains('NOTEE') => 10,
          final n? when n.contains('ANJ') => 0,
          _ => null,
        },
        statutCalcule: notes[key]?.every((s) => s == 'AJ') ?? false
            ? CoteStatut.absent
            : null,
      ),
  ]);
}

bool _justified(_Json c, _Json etat) => (c['notes'] as List).cast<_Json>().any(
  (n) => n['statut'] == 'AJ' && _key(n) == _key(etat),
);

String _etat(
  CoteClasse classe,
  List<CoteColumn> year,
  CoteCellTable cells,
  _Json etat,
) {
  final key = _key(etat);
  final cours = classe.allCours.firstWhere((c) => c.coursId == key.coursId);
  final column = year.firstWhere((c) => c.id == key.colonneId);
  if (!column.appliesTo(cours)) return 'NEUTRALISEE';
  final cell = cells.cell(key.studentId, key.coursId, key.colonneId);
  if (cell == null || cell.isBlank) return 'VIDE';
  if (cell.isNeutralised) return 'NEUTRALISEE';
  return cell.countedValue == 0 ? 'ZERO_ABSENCE' : 'NOTEE';
}

CoteClasse _calendrier(_Json c, Map<String, _Json> attendu) {
  final locked = (c['verrouillees'] as List).cast<String>();
  CoteAvancement? avancement(String id) => switch (attendu[id]) {
    final a? => CoteAvancement(
      statut: ResultsStatut.values.firstWhere((s) => s.wire == a['statut']),
      saisissable: a['saisissable'] as bool,
    ),
    null => null,
  };
  return CoteClasse(
    classroomId: 'c',
    decoupage: Decoupage.trimestre,
    periodes: [
      for (final (i, p) in (c['calendrier'] as List).cast<_Json>().indexed)
        CotePeriode(
          id: p['id'] as String,
          ordre: i + 1,
          libelle: p['id'] as String,
          courant: i == 0,
          locked: locked.contains('EX:${p['id']}'),
          examen: c['aExamen'] as bool
              ? const ColonneExamen.inconnue()
              : const ColonneExamen.absente(),
          avancementExamen: avancement('EX:${p['id']}'),
          sousPeriodes: [
            for (final (j, sp)
                in (p['sousPeriodes'] as List).cast<_Json>().indexed)
              CoteSousPeriode(
                id: sp['id'] as String,
                ordre: j + 1,
                locked: locked.contains(sp['id']),
                avancement: avancement(sp['id'] as String),
              ),
          ],
        ),
    ],
    rubriques: const [
      CoteRubrique(id: 'r', cours: [_plainCours]),
    ],
    eleves: const [],
  );
}
