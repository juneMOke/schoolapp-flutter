import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_label.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';

import '../../presentation/dashboard/class_dash_samples.dart';

void main() {
  final figures = ClassDashFigures.of(sampleBoard());

  List<String> ids(ClassDashQuestion q) => [
    for (final r in ClassDashTable.of(figures, q).rows) r.id,
  ];

  group('chiffres', () {
    test('tuiles, cycles et lignes donnent les mêmes totaux (TB1)', () {
      expect(figures.classCount, 21);
      expect(figures.load.total, 324);
      expect((figures.load.girls, figures.load.boys), (183, 141));
      expect(figures.inactive, 13);
      expect(
        [for (final c in figures.cycles) (c.load.total, c.inactive)],
        [(42, 1), (138, 4), (57, 3), (87, 5)],
      );
      expect(ClassDashFigures.loadOf(figures.rows), figures.load);
      expect(ClassDashFigures.inactiveOf(figures.rows), figures.inactive);
    });

    test('un inactif et un élève sans classe ne comptent pas (TB2)', () {
      final board = ClassesBoard(
        academicYearId: 'y',
        cycles: [
          BoardCycle(
            family: CycleFamily.primaire,
            name: 'Primaire',
            levels: [
              levelOf(
                'l',
                '1ère primaire',
                [
                  classOf(
                    'a',
                    '1ère A',
                    girls: 2,
                    suspended: [SuspensionReason.medical],
                  ),
                ],
                unplaced: [studentOf('x', gender: ClassGender.male)],
              ),
            ],
          ),
        ],
      );
      final f = ClassDashFigures.of(board);
      expect((f.load.total, f.load.boys, f.inactive), (2, 0, 1));
    });

    test('un cycle sans classe ne paraît pas', () {
      final f = ClassDashFigures.of(
        ClassesBoard(
          academicYearId: 'y',
          cycles: [
            BoardCycle(
              family: CycleFamily.cteb,
              name: 'CTEB',
              levels: [levelOf('l', '7ème', const [])],
            ),
          ],
        ),
      );
      expect(f.cycles, isEmpty);
      expect(f.average, 0);
      expect(f.chartCycle(null), isNull);
    });

    test('deux cycles de la même famille gardent des clés distinctes', () {
      final f = ClassDashFigures.of(
        ClassesBoard(
          academicYearId: 'y',
          cycles: [
            for (final id in ['c1', 'c2'])
              BoardCycle(
                family: CycleFamily.primaire,
                name: id,
                levels: [
                  levelOf('l-$id', '1ère', [classOf(id, 'A')], cycleId: id),
                ],
              ),
          ],
        ),
      );
      expect([for (final c in f.cycles) c.key], ['c1', 'c2']);
    });

    test('le graphique ouvre sur le primaire, sinon sur le premier', () {
      expect(figures.chartCycle(null)!.family, CycleFamily.primaire);
      expect(figures.chartCycle('cteb')!.family, CycleFamily.cteb);
      expect(figures.chartCycle('inconnu')!.family, CycleFamily.primaire);
      expect(figures.cycle('primaire')!.load.total / 6, 23.0);
    });

    test('une part sans personne vaut zéro', () {
      expect(ClassDashFigures.percent(0, 0), 0);
      expect(ClassDashFigures.percent(183, 324), 56);
    });
  });

  group('tableau (TB6)', () {
    test('par défaut : du plus grand effectif au plus petit, 10 par page', () {
      final table = ClassDashTable.of(figures, const ClassDashQuestion());
      expect(
        [for (final r in table.visible.take(3)) r.load.total],
        [34, 29, 25],
      );
      expect(table.visible, hasLength(10));
      expect((table.first, table.last, table.pages), (1, 10, 3));
    });

    test('à égalité, l\'ordre de la structure, dans les deux sens', () {
      final down = ids(const ClassDashQuestion());
      final up = ids(const ClassDashQuestion(ascending: true));
      expect(down.indexOf('P1-A') < down.indexOf('P3-A'), isTrue);
      expect(up.indexOf('P1-A') < up.indexOf('P3-A'), isTrue);
    });

    test('nom, part de filles, inactifs', () {
      expect(
        ids(
          const ClassDashQuestion(sort: ClassDashSort.name, ascending: true),
        ).first,
        'HG-8-A',
      );
      expect(
        ids(const ClassDashQuestion(sort: ClassDashSort.split)).first,
        'HG-4-A',
      );
      expect(
        ids(
          const ClassDashQuestion(sort: ClassDashSort.split, ascending: true),
        ).first,
        'P1-A',
      );
      expect(
        ids(const ClassDashQuestion(sort: ClassDashSort.inactive)).first,
        'CTEB7-A',
      );
    });

    test('recherche par nom, code et titulaire, sans accents', () {
      expect(ids(const ClassDashQuestion(search: 'pedagogique')), hasLength(4));
      expect(ids(const ClassDashQuestion(search: 'cteb7a')), ['CTEB7-A']);
      expect(ids(const ClassDashQuestion(search: 'NGALULA')), ['P5-A']);
      final none = ClassDashTable.of(
        figures,
        const ClassDashQuestion(search: 'zzz', page: 3),
      );
      expect((none.first, none.last, none.page, none.pages), (0, 0, 1, 1));
    });

    test('filtre de cycle ; un cycle inconnu ne vide rien', () {
      expect(ids(const ClassDashQuestion(cycleKey: 'cteb')), hasLength(2));
      expect(ids(const ClassDashQuestion(cycleKey: 'x')), hasLength(21));
    });

    test('une page trop loin revient à la dernière', () {
      final t = ClassDashTable.of(figures, const ClassDashQuestion(page: 9));
      expect((t.page, t.first, t.last), (3, 21, 21));
    });

    test('toucher une colonne : grand d\'abord, A d\'abord, puis renverse', () {
      const q = ClassDashQuestion(page: 2);
      final name = q.sortedBy(ClassDashSort.name);
      expect((name.ascending, name.page), (true, 1));
      expect(name.sortedBy(ClassDashSort.name).ascending, isFalse);
      expect(q.sortedBy(ClassDashSort.load).ascending, isTrue);
      expect(name.sortedBy(ClassDashSort.inactive).ascending, isFalse);
    });
  });

  group('nom court', () {
    String label(
      String level, {
      CycleFamily family = CycleFamily.primaire,
      List<String> letters = const ['A'],
      int at = 0,
    }) {
      final l = levelOf('l', level, [
        for (final x in letters) classOf(x, '$level $x'),
      ]);
      return ClassDashLabel.of(
        ClassDashRow(
          classroom: l.classes[at],
          level: l,
          family: family,
          cycleKey: 'k',
          order: 0,
        ),
      );
    }

    test('rang, option, lettre', () {
      expect(label('1ère primaire'), '1ère');
      expect(label('2ème primaire'), '2e');
      expect(label('2ème primaire', letters: ['A', 'B'], at: 1), '2e B');
      const hum = CycleFamily.humanites;
      expect(label('1ère scientifique', family: hum), '1ère Sci');
      expect(label('3ème Année Humanités Pédagogique', family: hum), '3e Péd');
      expect(label('Crèche'), 'Crèche');
    });
  });
}
