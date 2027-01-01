import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';

import '../bloc/fake_cotes_repository.dart';

CoteCell _cell(String col, String student, String cours, double cote) =>
    CoteCell(
      key: CoteCellKey(
        studentId: student,
        coursId: cours,
        colonneId: col,
        nature: col.startsWith('S')
            ? CoteNature.examen
            : CoteNature.sousPeriode,
      ),
      serverCote: cote,
    );

CoteStepBoard _board([List<CoteCell> cells = const []]) => CoteStepBoard.of(
  classe: demoClasse,
  year: yearColumns(demoClasse),
  eleves: demoClasse.eleves,
  cours: demoClasse.allCours,
  cells: CoteCellTable.of(cells),
);

void main() {
  group('statut des étapes (S2)', () {
    test('rien de saisi : seule la première étape vierge est ouverte', () {
      final board = _board();

      expect(board.stepOf('P1')!.status, CoteStepStatus.open);
      expect(board.stepOf('P2')!.status, CoteStepStatus.upcoming);
      expect(board.stepOf('P2')!.selectable, isFalse);
    });

    test(
      'toutes ses colonnes verrouillées : l\'étape est close, et se lit',
      () {
        final p3 = _board().stepOf('P3')!;

        expect(p3.status, CoteStepStatus.closed);
        expect(p3.selectable, isTrue);
      },
    );

    test('une étape entamée est ouverte, même après une vierge', () {
      final board = _board([_cell('P2', 'e1', 'fr', 12)]);

      expect(board.stepOf('P1')!.status, CoteStepStatus.open);
      expect(board.stepOf('P2')!.status, CoteStepStatus.open);
    });
  });

  group('statut servi (Résultats v2, §4)', () {
    CoteAvancement at(ResultsStatut statut, {required bool saisissable}) =>
        CoteAvancement(statut: statut, saisissable: saisissable);

    CoteStepBoard served(
      CoteAvancement p1,
      CoteAvancement p2, [
      List<CoteCell> cells = const [],
    ]) {
      final classe = CoteClasse(
        classroomId: 'c1',
        decoupage: demoClasse.decoupage,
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
                avancement: p1,
              ),
              CoteSousPeriode(
                id: 'P2',
                ordre: 2,
                locked: false,
                avancement: p2,
              ),
            ],
            avancementExamen: at(ResultsStatut.aVenir, saisissable: false),
          ),
        ],
        rubriques: demoClasse.rubriques,
        eleves: demoClasse.eleves,
      );
      return CoteStepBoard.of(
        classe: classe,
        year: yearColumns(classe),
        eleves: classe.eleves,
        cours: classe.allCours,
        cells: CoteCellTable.of(cells),
      );
    }

    test('le serveur ouvre deux étapes vierges à la fois', () {
      final board = served(
        at(ResultsStatut.enCours, saisissable: true),
        at(ResultsStatut.enCours, saisissable: true),
      );

      expect(board.stepOf('P2')!.status, CoteStepStatus.open);
      expect(board.stepOf('S1')!.selectable, isFalse);
    });

    test('à venir mais saisissable : elle se choisit', () {
      final p1 = served(
        at(ResultsStatut.aVenir, saisissable: true),
        at(ResultsStatut.aVenir, saisissable: false),
      );

      expect(p1.stepOf('P1')!.status, CoteStepStatus.upcoming);
      expect(p1.defaultStep?.id, 'P1');
      expect(p1.stepOf('P2')!.selectable, isFalse);
    });

    test('une note saisie ici suffit à garder l\'étape ouverte', () {
      final board = served(
        at(ResultsStatut.enCours, saisissable: true),
        at(ResultsStatut.aVenir, saisissable: false),
        [_cell('P2', 'e1', 'fr', 12)],
      );

      expect(board.stepOf('P2')!.selectable, isTrue);
    });
  });

  group('étape par défaut (S4)', () {
    test('la première ouverte et incomplète', () {
      expect(_board().defaultStep?.id, 'P1');
    });

    test('une étape complète cède la place à la suivante ouverte', () {
      final board = _board([
        for (final e in demoClasse.eleves) ...[
          _cell('P1', e.studentId, 'fr', 12),
          _cell('P1', e.studentId, 'eps', 7),
          _cell('P2', e.studentId, 'fr', 10),
        ],
      ]);

      expect(board.stepOf('P1')!.progress.complete, isTrue);
      expect(board.defaultStep?.id, 'P2');
    });

    test('une étape inconnue se résout sur l\'étape par défaut', () {
      final board = _board();

      expect(board.resolve('inconnue')?.id, board.defaultStep?.id);
      expect(board.resolve('P3')?.id, 'P3');
    });
  });

  group('cours par domaine (S11)', () {
    CoteCourseItem item(CoteCours c) =>
        CoteCourseItem(cours: c, done: 0, max: c.maxJournalier);

    test('dans l\'ordre du bulletin, une teinte par domaine', () {
      final domains = CoteCourseDomain.of(demoClasse, [
        item(demoEps),
        item(demoFr),
      ]);

      expect(domains.map((d) => d.label), [
        'Domaine des Langues',
        'Développement personnel',
      ]);
      expect(domains.first.items.single.cours, demoFr);
      expect(domains.first.tone, CourseDomainTones.forIndex(0));
      expect(domains.last.tone, CourseDomainTones.forIndex(1));
    });

    test('complet : toutes les lignes, et aucune hors barème', () {
      expect(
        const CoteCourseItem(cours: demoFr, done: 2, max: 20).completeFor(2),
        isTrue,
      );
      expect(
        const CoteCourseItem(
          cours: demoFr,
          done: 2,
          max: 20,
          invalid: 1,
        ).completeFor(2),
        isFalse,
      );
    });
  });
}
