import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

import '../presentation/bloc/fake_cotes_repository.dart';

/// Règles communes de Résultats v2 (contrat §1) : absent et dispensé sont
/// renseignés, et hors calcul.
void main() {
  const calculator = CoteCalculator();

  CoteCell cell(
    String col, {
    double? cote,
    CoteStatut? statut,
    double? calculee,
    CoteStatut? statutCalcule,
  }) => CoteCell(
    key: demoKey(col),
    serverCote: cote,
    serverStatut: statut,
    calculee: calculee,
    statutCalcule: statutCalcule,
  );

  CoteEleveCalc calc(
    List<CoteCell> cells, {
    List<CoteCours> cours = const [demoFr],
    CoteClasse classe = demoClasse,
  }) => calculator.calcEleve(
    studentId: 'e1',
    cours: cours,
    columns: columnsFor(
      classe,
      const CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
    ),
    cells: CoteCellTable.of(cells),
  );

  group('une case', () {
    test('un statut posé cache la moyenne des évaluations', () {
      final c = cell('P1', statut: CoteStatut.absent, calculee: 12);

      expect(c.displayedValue, isNull);
      expect(c.displayedStatut, CoteStatut.absent);
      expect(c.isFilled, isTrue);
      expect(c.isCalculated, isFalse);
    });

    test('une note posée prime sur les évaluations « absent justifié »', () {
      final c = cell('P1', cote: 8, statutCalcule: CoteStatut.absent);

      expect(c.displayedValue, 8);
      expect(c.displayedStatut, isNull);
    });

    test('évaluations toutes justifiées : renseignée, et calculée', () {
      final c = cell('P1', statutCalcule: CoteStatut.absent);

      expect(c.isFilled, isTrue);
      expect(c.isNeutralised, isTrue);
      expect(c.isCalculated, isTrue);
    });

    test('une frappe remplace le statut ; la vider le retire', () {
      final absent = cell('P1', statut: CoteStatut.absent);

      expect(absent.withDraft(7).displayedStatut, isNull);
      expect(absent.withDraft(null).isBlank, isTrue);
    });

    test('« C\'est juste » garde la note ; une frappe retire la marque', () {
      final confirmed = cell('P1', cote: 0).confirmed();

      expect(confirmed.displayedValue, 0);
      expect(confirmed.isVerified, isTrue);
      expect(confirmed.withDraft(3).isVerified, isFalse);
    });
  });

  group('le calcul d\'un élève', () {
    test('neutralisée : ni points ni maximum, mais renseignée', () {
      final c = calc([
        cell('P1', cote: 15),
        cell('P2', statut: CoteStatut.dispense),
        cell('S1', cote: 20),
      ]);

      expect((c.total, c.maxFilled, c.maxScope), (3500, 6000, 6000));
      expect((c.filled, c.cells), (3, 3));
      expect(c.complete, isTrue);
    });

    test('un zéro compte, une case vide manque', () {
      final c = calc([cell('P1', cote: 0), cell('P2', cote: 10)]);

      expect((c.total, c.maxFilled, c.maxScope), (1000, 4000, 8000));
      expect(c.provisoire, isTrue);
    });

    test('partout absent : complet, mais pas classé', () {
      final c = calc([
        for (final col in ['P1', 'P2', 'S1'])
          cell(col, statut: CoteStatut.absent),
      ]);

      expect(c.complete, isTrue);
      expect(c.pct, isNull);
      expect(calculator.rank({'e1': c}).rangs, isEmpty);
    });

    test('cours « sans examen » sur la période : sa case disparaît', () {
      const fr = CoteCours(
        coursId: 'fr',
        branche: 'Français',
        maxJournalier: 20,
        maxExamen: 40,
        sansExamen: {'S1'},
      );
      final c = calc([cell('P1', cote: 15)], cours: const [fr]);

      expect((c.cells, c.maxScope), (2, 4000));
      expect(fr.hasExamenIn('S2'), isTrue);
    });
  });

  group('une étape en deux notes', () {
    const maths = CoteCours(
      coursId: 'fr',
      branche: 'Maths',
      maxJournalier: 20,
      maxExamen: 0,
      maxEvalSousPeriode: 20,
    );
    const classe = CoteClasse(
      classroomId: 'c1',
      decoupage: Decoupage.semestre,
      periodes: [
        CotePeriode(
          id: 'S1',
          ordre: 1,
          libelle: 'S1',
          courant: true,
          locked: false,
          sousPeriodes: [
            CoteSousPeriode(
              id: 'P1',
              ordre: 1,
              locked: false,
              evaluation: CoteEvalEtape(id: 'EE', locked: false),
            ),
          ],
        ),
      ],
      rubriques: [
        CoteRubrique(id: 'r', cours: [maths]),
      ],
      eleves: [],
    );
    CoteCell ee({double? cote, CoteStatut? statut}) => CoteCell(
      key: const CoteCellKey(
        studentId: 'e1',
        coursId: 'fr',
        colonneId: 'EE',
        nature: CoteNature.evalEtape,
      ),
      serverCote: cote,
      serverStatut: statut,
    );
    CoteEleveCalc of(List<CoteCell> cells) =>
        calc(cells, cours: const [maths], classe: classe);

    test('une neutralisée : l\'étape vaut l\'autre note', () {
      final c = of([cell('P1', cote: 14), ee(statut: CoteStatut.absent)]);

      expect((c.total, c.maxFilled), (1400, 2000));
    });

    test('une vide : elle compte 0, comme avant', () {
      expect(of([cell('P1', cote: 14)]).total, 700);
    });

    test('neutralisée et vide : l\'étape est vide, son maximum reste', () {
      final c = of([cell('P1', statut: CoteStatut.absent)]);

      expect((c.total, c.maxFilled, c.maxScope), (0, 0, 2000));
    });

    test('les deux neutralisées : l\'étape sort du calcul', () {
      final c = of([
        cell('P1', statut: CoteStatut.absent),
        ee(statut: CoteStatut.dispense),
      ]);

      expect((c.maxScope, c.filled), (0, 2));
    });
  });
}
