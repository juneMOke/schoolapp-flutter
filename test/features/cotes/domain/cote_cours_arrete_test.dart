import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_scope.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_calculator.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_units.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_focus_registry.dart';

import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';

import '../presentation/bloc/fake_cotes_repository.dart';

/// Un cours arrêté : ses notes comptent, rien ne s'y saisit, et ses étapes sans
/// note quittent le calcul.
void main() {
  CoteCours fr({Set<String> hors = const {}, Set<String> exam = const {}}) =>
      CoteCours(
        coursId: 'fr',
        branche: 'Français',
        maxJournalier: 20,
        maxExamen: 40,
        arrete: true,
        epreuvesHorsCalcul: hors,
        sansExamen: exam,
      );
  final year = yearColumns(demoClasse);
  CoteColumn column(String id) => year.firstWhere((c) => c.id == id);
  final cells = CoteCellTable.of([
    CoteCell(key: demoKey('P1'), serverCote: 15),
  ]);

  CoteEleveCalc calc(CoteCours cours) => const CoteCalculator().calcEleve(
    studentId: 'e1',
    cours: [cours],
    columns: columnsFor(
      demoClasse,
      const CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
    ),
    cells: cells,
  );

  test('aucune case ne se saisit', () {
    expect(CoteFocusRegistry.isEditable(demoFr, column('P1')), isTrue);
    expect(CoteFocusRegistry.isEditable(fr(), column('P1')), isFalse);
  });

  test('une note manquante ne laisse pas l\'élève incomplet', () {
    expect(calc(demoFr).complete, isFalse);
    expect(calc(fr()).complete, isTrue);
    expect(calc(fr()).total, 1500);
  });

  test('une étape et un examen sans note quittent les maxima', () {
    final c = calc(fr(hors: {'P2'}, exam: {'S1'}));
    expect(c.maxScope, 2000);
    expect(column('P2').appliesTo(fr(hors: {'P2'})), isFalse);
    expect(column('TOT:S1').maxFor(fr()), 80);
    expect(column('TOT:S1').maxFor(fr(hors: {'P2'}, exam: {'S1'})), 20);
  });

  group('une étape en deux notes', () {
    const classe = CoteClasse(
      classroomId: 'c1',
      decoupage: Decoupage.semestre,
      periodes: [
        CotePeriode(
          id: 'S1',
          ordre: 1,
          libelle: 'Semestre 1',
          courant: true,
          locked: false,
          sousPeriodes: [
            CoteSousPeriode(
              id: 'P1',
              ordre: 1,
              locked: false,
              evaluation: CoteEvalEtape(id: 'E1', locked: false),
            ),
          ],
        ),
      ],
      rubriques: [],
      eleves: [],
    );
    final columns = columnsFor(
      classe,
      const CoteScope(portee: CotePortee.groupe, cibleId: 'S1'),
    );
    CoteCours two({bool te = false, bool ee = false}) => CoteCours(
      coursId: 'fr',
      branche: 'Français',
      maxJournalier: 20,
      maxExamen: 0,
      maxEvalSousPeriode: 20,
      arrete: true,
      epreuvesHorsCalcul: {if (te) 'P1'},
      evalsHorsCalcul: {if (ee) 'P1'},
    );
    (int, int, int, int) scores(CoteCours cours, CoteCell cell) {
      final cells = CoteCellTable.of([cell]);
      final calc = const CoteCalculator().calcEleve(
        studentId: 'e1',
        cours: [cours],
        columns: columns,
        cells: cells,
      );
      final group = const CoteCalculator().columnScore(
        studentId: 'e1',
        cours: [cours],
        column: yearColumns(classe).last,
        year: yearColumns(classe),
        cells: cells,
      );
      return (calc.total, calc.maxScope, group.total, group.maxFilled);
    }

    test('la seule note restante vaut l\'étape, sur le même maximum', () {
      expect(
        scores(two(ee: true), CoteCell(key: demoKey('P1'), serverCote: 15)),
        (1500, 2000, 1500, 2000),
      );
      expect(
        scores(
          two(te: true),
          const CoteCell(
            key: CoteCellKey(
              studentId: 'e1',
              coursId: 'fr',
              colonneId: 'E1',
              nature: CoteNature.evalEtape,
            ),
            serverCote: 12,
          ),
        ),
        (1200, 2000, 1200, 2000),
      );
    });

    test('sans aucune des deux, l\'étape sort avec son maximum', () {
      final out = two(te: true, ee: true);
      expect(scores(out, CoteCell(key: demoKey('P2'), serverCote: 1)), (
        0,
        0,
        0,
        0,
      ));
      expect(yearColumns(classe).last.maxFor(out), 0);
    });
  });

  test('l\'avancement de l\'étape n\'attend plus ses notes', () {
    final unit = CoteCourseUnit.of(year).firstWhere((u) => u.id == 'P2');
    final progress = CoteCourseProgress.ofUnit(
      eleves: const [CoteEleve(studentId: 'e1', lastName: 'A', firstName: 'B')],
      cours: [fr()],
      unit: unit,
      cells: cells,
    );
    expect(progress.expected, 0);
  });
}
