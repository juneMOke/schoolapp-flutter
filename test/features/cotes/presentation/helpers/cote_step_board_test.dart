import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/course_domain_tones.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_cell.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/features/cotes/domain/services/cote_columns.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_course_domains.dart';
import 'package:school_app_flutter/features/cotes/presentation/helpers/cote_step_board.dart';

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

      expect(board.stepOf('P1')!.progress, 1);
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
