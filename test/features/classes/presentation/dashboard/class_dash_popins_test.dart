import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/pages/classes_dash_windows.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/popins/class_dash_student_tile.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_table_cells.dart';

import 'class_dash_harness.dart';
import 'class_dash_samples.dart';

void main() {
  const window = Size(1280, 2600);

  Future<ClassDashBench> open(
    WidgetTester tester,
    String name, {
    List<String>? permissions,
    String location = '/home/classes-dashboard',
  }) async {
    final bench = ClassDashBench();
    await bench.pump(
      tester,
      size: window,
      location: location,
      permissions:
          permissions ??
          const ['classroom.stats.read', 'classroom.read', 'enrollment.read'],
    );
    await tester.tap(
      find.descendant(
        of: find.byType(ClassDashNameCell),
        matching: find.text(name),
      ),
    );
    await tester.pumpAndSettle();
    return bench;
  }

  int students(WidgetTester tester) => tester
      .widget<ClassDashStudentList>(find.byType(ClassDashStudentList))
      .students
      .length;

  testWidgets('la classe : chiffres, actifs, inactifs, recherche (TB7)', (
    tester,
  ) async {
    await open(tester, '7ème CTEB A');
    expect(find.text('7ÈME CTEB'), findsOneWidget);
    expect(find.text('65 % de filles'), findsOneWidget);
    expect(find.text('35 % de garçons'), findsOneWidget);
    expect(find.text('1 / 21'), findsOneWidget);
    expect(students(tester), 34);

    await tester.tap(find.text('Inactifs').last);
    await tester.pumpAndSettle();
    expect(students(tester), 2);
    expect(
      find.text('Transfert vers une autre école · depuis le 13 déc. 2026'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).last, 'mbuyi rut');
    await tester.pumpAndSettle();
    expect(students(tester), 1);
    await tester.enterText(find.byType(TextField).last, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucun élève ne correspond.'), findsOneWidget);
  });

  testWidgets('suivante suit le tableau filtré (TB7)', (tester) async {
    await open(
      tester,
      '7ème CTEB A',
      location: '/home/classes-dashboard?filtre=cteb',
    );
    expect(find.text('1 / 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Classe suivante'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('8ÈME CTEB'), findsOneWidget);
  });

  test('une classe hors du filtre se suit dans toutes les classes', () {
    final figures = ClassDashFigures.of(sampleBoard());
    const question = ClassDashQuestion(cycleKey: 'cteb');
    final inside = figures.cycle('cteb')!.rows.first;
    final outside = figures.cycle('primaire')!.rows.first;
    expect(
      ClassesDashWindows.rowsAround(figures, inside, question),
      hasLength(2),
    );
    expect(
      ClassesDashWindows.rowsAround(figures, outside, question),
      hasLength(21),
    );
  });

  testWidgets('les inactifs : motifs comptés, filtre, classe ouverte (TB8)', (
    tester,
  ) async {
    await ClassDashBench().pump(tester, size: window);
    await tester.tap(find.text('INACTIFS').first);
    await tester.pumpAndSettle();
    expect(find.text('13 élèves inactifs'), findsOneWidget);
    expect(find.text('Tous · 13'), findsOneWidget);
    await tester.tap(find.text('Transfert vers une autre école · 5'));
    await tester.pumpAndSettle();
    expect(students(tester), 5);
    await tester.tap(find.text('7ème CTEB A').last);
    await tester.pumpAndSettle();
    expect(find.text('7ÈME CTEB'), findsOneWidget);
    // La fenêtre s'ouvre sur les inactifs de la classe.
    expect(students(tester), 2);
  });

  testWidgets('liens : le niveau et la classe dans l\'adresse (TB9)', (
    tester,
  ) async {
    var bench = await open(tester, '7ème CTEB A');
    await tester.tap(find.text('Répartition des élèves'));
    await tester.pumpAndSettle();
    expect(bench.address, '/home/organisation?level=CTEB7');
    await tester.pumpWidget(const SizedBox());
    bench = await open(tester, '7ème CTEB A');
    await tester.tap(find.text('Listes d’élèves'));
    await tester.pumpAndSettle();
    expect(bench.address, '/home/classes-list?class=CTEB7-A');
  });

  testWidgets('sans enrollment.read, un élève ne s\'ouvre pas', (tester) async {
    await open(
      tester,
      '7ème CTEB A',
      permissions: const ['classroom.stats.read'],
    );
    final tile = tester.widget<ClassDashStudentTile>(
      find.byType(ClassDashStudentTile).first,
    );
    expect(tile.onTap, isNull);
    expect(find.text('Répartition des élèves'), findsNothing);
  });
}
