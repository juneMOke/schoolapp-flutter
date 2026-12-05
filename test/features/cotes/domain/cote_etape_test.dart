import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/cotes/data/models/cote_classe_dto.dart';
import 'package:school_app_flutter/features/cotes/data/models/cote_delta_dto.dart';
import 'package:school_app_flutter/features/cotes/data/models/cote_push_models.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_etape.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

/// Une grille CPL : 2 étapes par semestre, chacune en deux notes /100, sans
/// examen. `geo` n'a pas d'éval d'étape (grille mixte).
const _math = CoteCours(
  coursId: 'math',
  branche: 'Maths',
  maxJournalier: 100,
  maxExamen: 0,
  maxEvalSousPeriode: 100,
);
const _geo = CoteCours(
  coursId: 'geo',
  branche: 'Géographie',
  maxJournalier: 100,
  maxExamen: 0,
);

const _classe = CoteClasse(
  classroomId: 'c',
  decoupage: Decoupage.semestre,
  periodes: [
    CotePeriode(
      id: 'S1',
      ordre: 1,
      libelle: 'Semestre 1',
      courant: true,
      locked: false,
      examen: ColonneExamen.absente(),
      sousPeriodes: [
        CoteSousPeriode(
          id: 'P1',
          ordre: 1,
          locked: false,
          evaluation: CoteEvalEtape(id: 'E1', locked: false),
        ),
        CoteSousPeriode(
          id: 'P2',
          ordre: 2,
          locked: false,
          evaluation: CoteEvalEtape(id: 'E2', locked: true),
        ),
      ],
    ),
  ],
  rubriques: [
    CoteRubrique(id: 'r', cours: [_math, _geo]),
  ],
  eleves: [],
);

CoteCell _cell(String col, double value, {String cours = 'math'}) => CoteCell(
  key: CoteCellKey(
    studentId: 'e',
    coursId: cours,
    colonneId: col,
    nature: col.startsWith('E') ? CoteNature.evalEtape : CoteNature.sousPeriode,
  ),
  serverCote: value,
);

void main() {
  const calculator = CoteCalculator();
  final year = yearColumns(_classe);

  group('colonnes', () {
    test('par étape : TE, EE, puis la moyenne ; un total par groupe', () {
      expect(year.map((c) => c.id), [
        'P1',
        'E1',
        'ETP:P1',
        'P2',
        'E2',
        'ETP:P2',
        'TOT:S1',
      ]);
      expect(year[1].kind, CoteColumnKind.evalEtape);
      expect(year[1].numero, 1);
      expect(year[2].isInput, isFalse);
      expect(year[4].locked, isTrue, reason: 'le verrou de l\'éval');
    });

    test('le groupe montre la moyenne, la colonne seule non', () {
      final groupe = columnsFor(
        _classe,
        const CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
      );
      expect(groupe.map((c) => c.id), contains('ETP:P1'));
      expect(groupe.map((c) => c.id), isNot(contains('TOT:S1')));
    });

    test('l\'éval ne s\'applique qu\'aux cours qui en ont une', () {
      expect(year[1].appliesTo(_math), isTrue);
      expect(year[1].appliesTo(_geo), isFalse);
    });
  });

  group('calcul', () {
    CoteEleveCalc calc(List<CoteCell> cells, List<CoteColumn> columns) =>
        calculator.calcEleve(
          studentId: 'e',
          cours: const [_math],
          columns: columns,
          cells: CoteCellTable.of(cells),
        );

    final groupe = columnsFor(
      _classe,
      const CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
    );

    test('l\'étape vaut la moyenne des deux notes, sur un seul maximum', () {
      final result = calc([_cell('P1', 80), _cell('E1', 70)], groupe);
      expect(result.total, 7500);
      expect(result.maxFilled, 10000);
      expect(result.maxScope, 20000);
      expect(result.filled, 2);
      expect(result.cells, 4);
    });

    test('une note seule : l\'autre compte 0', () {
      final result = calc([_cell('P1', 80)], groupe);
      expect(result.total, 4000);
      expect(result.maxFilled, 10000);
    });

    test('la colonne seule (téléphone) compte pour elle-même', () {
      final eval = columnsFor(
        _classe,
        const CoteScope(portee: CotePortee.colonne, cibleId: 'E1'),
      );
      final result = calc([_cell('P1', 80), _cell('E1', 70)], eval);
      expect(result.total, 7000);
      expect(result.maxScope, 10000);
    });

    test('la case « :2 » et sa partialité', () {
      final cells = CoteCellTable.of([_cell('P1', 66.67), _cell('E1', 50)]);
      expect(
        calculator.etape(
          studentId: 'e',
          course: _math,
          column: year[2],
          cells: cells,
        ),
        const CoteEtape(5834),
      );
      expect(
        calculator.etape(
          studentId: 'e',
          course: _math,
          column: year[5],
          cells: cells,
        ),
        isNull,
      );
    });

    test('le total du groupe additionne les étapes', () {
      final cells = CoteCellTable.of([
        _cell('P1', 80),
        _cell('E1', 70),
        _cell('P2', 60),
        _cell('P1', 90, cours: 'geo'),
      ]);
      final total = year.last;
      expect(
        calculator
            .columnScore(
              studentId: 'e',
              cours: const [_math],
              column: total,
              year: year,
              cells: cells,
            )
            .total,
        7500 + 3000,
      );
      expect(
        calculator.columnSum(
          studentId: 'e',
          cours: const [_geo],
          column: total,
          year: year,
          cells: cells,
        ),
        9000,
        reason: 'sans éval, l\'étape est son total épreuves',
      );
    });
  });

  group('fil', () {
    test('une cellule d\'éval se lit par evalSousPeriodeId', () {
      final cellule = CoteCelluleDto.tryParse({
        'studentId': 'e',
        'coursId': 'math',
        'sousPeriodeId': null,
        'periodeScolaireId': null,
        'evalSousPeriodeId': 'E1',
        'cote': 70,
      })!;
      expect(cellule.nature, CoteNature.evalEtape);
      expect(cellule.colonneId, 'E1');
    });

    test('deux ids à la fois : la ligne est sautée', () {
      final raw = {
        'studentId': 'e',
        'coursId': 'math',
        'sousPeriodeId': 'P1',
        'evalSousPeriodeId': 'E1',
      };
      expect(CoteCelluleDto.tryParse(raw), isNull);
      expect(CoteDeltaDto.tryParse(raw), isNull);
    });

    test('la structure porte l\'éval et son barème', () {
      final classe = coteClasseFromStructure({
        'classroomId': 'c',
        'periodType': 'SEMESTER',
        'periodes': [
          {
            'id': 'S1',
            'ordre': 1,
            'sousPeriodes': [
              {
                'id': 'P1',
                'ordre': 1,
                'libelle': 'Total épreuves 1',
                'libelleCourt': 'TE1',
                'evaluation': {
                  'id': 'E1',
                  'libelle': 'Éval. étape 1',
                  'libelleCourt': 'EÉ1',
                  'locked': true,
                },
              },
            ],
          },
        ],
        'rubriques': [
          {
            'id': 'r',
            'cours': [
              {
                'coursId': 'math',
                'branche': 'Maths',
                'maxJournalier': 100,
                'maxExamen': 0,
                'maxEvalSousPeriode': 100,
              },
            ],
          },
        ],
        'eleves': <Object?>[],
      });
      final sp = classe.periodes.single.sousPeriodes.single;
      expect(sp.evaluation?.id, 'E1');
      expect(sp.evaluation?.locked, isTrue);
      expect(sp.evaluation?.intitule?.libelleCourt, 'EÉ1');
      expect(classe.allCours.single.maxEvalSousPeriode, 100);
    });

    test('l\'envoi porte l\'id dans le seul champ de sa nature', () {
      final json = const CoteLineDto(
        key: CoteCellKey(
          studentId: 'e',
          coursId: 'math',
          colonneId: 'E1',
          nature: CoteNature.evalEtape,
        ),
        valeur: 70,
        updatedAtMs: 0,
      ).toJson();
      expect(json['evalSousPeriodeId'], 'E1');
      expect(json['sousPeriodeId'], isNull);
      expect(json['periodeScolaireId'], isNull);
    });
  });
}
