import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/widgets/course/trend_chart.dart';

import '../../helpers/capture_bench.dart';
import 'class_evaluations_fixture.dart';

void main() {
  final bench = CeBench();

  setUpAll(() => CaptureBench.realFonts = true);

  testWidgets('les cours à surveiller, un cours arrêté à part', (tester) async {
    bench.serve();
    await bench.show(tester);
    expect(find.text('56 sur 68 évaluations notées'), findsOneWidget);
    expect(find.text('4 élèves à surveiller'), findsOneWidget);
    expect(find.text('-4 points'), findsOneWidget);
    expect(find.text('Cours arrêté'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('un élève dit pourquoi, et mène au cours', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.text('Élèves en difficulté'));
    expect(find.text('Dans trois cours ou plus · 1 élève'), findsOneWidget);
    expect(find.text('Dans un ou deux cours · 1 élève'), findsOneWidget);
    expect(find.text('et 1 autre'), findsOneWidget);
    await bench.tap(tester, find.text('Ilunga Ngoy Grâce'));
    expect(find.text('2 sur 2'), findsOneWidget);
    await bench.tap(
      tester,
      find.text(
        'Moins de 50\u00a0%, baisse de 16 points, 2 absences non justifiées',
      ),
    );
    expect(bench.cubit.state.courseId, 'c1');
    expect(find.text('Évaluations de 7e CTEB A'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('suivre un élève pose sa courbe', (tester) async {
    bench.serve();
    await bench.show(tester);
    bench.cubit
      ..openCourse('c1')
      ..showCourseTab(CourseTab.students);
    await tester.pumpAndSettle();
    expect(find.text('Signalés (2)'), findsOneWidget);
    expect(find.text('Nsimba Lukoki Esther'), findsNothing);
    await bench.tap(
      tester,
      find.byTooltip('Suivre Kabeya Mwamba Jean sur la courbe'),
    );
    final chart = tester.widget<TrendChart>(find.byType(TrendChart));
    expect(chart.classroom, [66, 61.5, 48]);
    expect(chart.student, [30, 26, 22]);
    await bench.close(tester);
  });

  testWidgets('les notes se lisent sans jamais se modifier', (tester) async {
    bench.serve();
    await bench.show(tester);
    bench.cubit
      ..openEvaluation('e2', courseId: 'c1')
      ..showSheetTab(SheetTab.marks);
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsNothing);
    expect(
      find.text("L'écart se lit par rapport à « Interrogation 2 »."),
      findsOneWidget,
    );
    expect(find.text('Absence justifiée'), findsOneWidget);
    await bench.tap(tester, find.text('Moins de 50\u00a0% (2)'));
    expect(find.text('Nsimba Lukoki Esther'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('des notes saisies ne sont plus attendues', (tester) async {
    bench.serve();
    when(() => bench.repository.evaluation('e2')).thenAnswer(
      (_) async =>
          Right(ClassEvaluationsWire.evaluation(ceSheetPage(published: false))),
    );
    await bench.show(tester);
    bench.cubit.openEvaluation('e2', courseId: 'c1');
    await tester.pumpAndSettle();
    expect(find.text('Notes non publiées'), findsOneWidget);
    expect(find.text('Notes attendues'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('un sujet vide ne demande rien à la direction', (tester) async {
    bench.serve();
    await bench.show(tester);
    bench.cubit
      ..openEvaluation('e9', courseId: 'c1')
      ..showSheetTab(SheetTab.subject);
    await tester.pumpAndSettle();
    expect(find.text("Le sujet n'est pas encore rédigé."), findsOneWidget);
    expect(find.textContaining('Ajoutez les questions'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('classe sans élève, et panne', (tester) async {
    bench.serve(classroom: cePage(students: 0));
    await bench.show(tester);
    expect(find.text('Aucun élève dans cette classe'), findsOneWidget);
    await bench.close(tester);

    bench.serve();
    when(
      () => bench.repository.classroom(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('x')));
    await bench.show(tester);
    expect(find.text('Réessayer'), findsOneWidget);
    await bench.close(tester);
  });
}
