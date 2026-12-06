import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/cotes/data/models/cote_classe_dto.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';

/// Une classe CPL telle que `GET /academics/cotes` la rend : quatre étapes
/// rangées dans deux semestres, chacune en deux notes ; l'étape 1 est scellée.
Map<String, dynamic> _cpl({String unite = 'ETAPE'}) => {
  'classroomId': 'c1',
  'periodType': 'SEMESTER',
  'uniteBulletin': unite,
  'periodes': [
    for (final (s, courant) in [(1, true), (2, false)])
      {
        'id': 'S$s',
        'ordre': s,
        'libelle': 'Semestre $s',
        'courant': courant,
        'locked': false,
        'examen': null,
        'sousPeriodes': [
          for (final n in [2 * s - 1, 2 * s])
            {
              'id': 'P$n',
              'ordre': n,
              'locked': n == 1,
              'evaluation': {'id': 'E$n', 'locked': n == 1},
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
};

void main() {
  group('par étape', () {
    final classe = coteClasseFromStructure(_cpl());

    test('chaque étape est un groupe, sans semestre', () {
      expect(classe.unite, UniteBulletin.etape);
      expect(classe.periodes.map((p) => p.id), ['P1', 'P2', 'P3', 'P4']);
      expect(classe.periodes.map((p) => p.ordre), [1, 2, 3, 4]);
      // Sans intitulé, l'écran nomme l'étape lui-même.
      expect(classe.periodes.first.libelle, isEmpty);
    });

    test('l\'étape en cours est la première ouverte du semestre en cours', () {
      expect(classe.periodes.where((p) => p.courant).map((p) => p.id), ['P2']);
      expect(classe.periodes.first.locked, isTrue);
    });

    test('ni total de groupe ni « Tot. S1 » : TE, EÉ et la moyenne', () {
      final year = yearColumns(classe);

      expect(year.map((c) => c.id), [
        for (final n in [1, 2, 3, 4]) ...['P$n', 'E$n', 'ETP:P$n'],
      ]);
      expect(year.where((c) => c.kind == CoteColumnKind.totalGroupe), isEmpty);
    });

    test('une étape scellée garde ses deux notes fermées', () {
      final year = yearColumns(classe);

      expect(year.firstWhere((c) => c.id == 'P1').locked, isTrue);
      expect(year.firstWhere((c) => c.id == 'E1').locked, isTrue);
      expect(year.firstWhere((c) => c.id == 'P2').locked, isFalse);
    });

    test('la portée « une étape » ouvre sur l\'étape en cours', () {
      final scope = defaultScope(classe);

      expect(scope, const CoteScope(portee: CotePortee.groupe, cibleId: 'P2'));
      expect(columnsFor(classe, scope).map((c) => c.id), [
        'P2',
        'E2',
        'ETP:P2',
      ]);
    });
  });

  test('par période (ou absent) : les semestres, inchangés', () {
    final classe = coteClasseFromStructure(_cpl(unite: 'PERIODE'));

    expect(classe.unite, UniteBulletin.periode);
    expect(classe.periodes.map((p) => p.id), ['S1', 'S2']);
    expect(yearColumns(classe).map((c) => c.id), contains('TOT:S1'));
    expect(
      coteClasseFromStructure(_cpl()..remove('uniteBulletin')).unite,
      UniteBulletin.periode,
    );
  });
}
