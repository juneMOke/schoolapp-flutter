import 'package:dartz/dartz.dart' show Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/presentation/cubit/class_evaluations_cubit.dart';

import '../../helpers/capture_bench.dart';
import '../class_courses/class_courses_fixture.dart' show ccFormats;
import 'class_evaluations_fixture.dart';

void main() {
  final bench = CeBench();

  setUpAll(() => CaptureBench.realFonts = true);

  for (final (name, size, scale) in ccFormats) {
    testWidgets('tient en $name', (tester) async {
      Future<void> check(String screen) async {
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$name $screen');
        await CaptureBench.shoot(tester, 'ce_${name}_$screen');
      }

      bench.serve();
      await bench.show(tester, size: size, scale: scale, manage: true);
      await check('1_cours');
      await bench.tap(tester, find.text('Algèbre'));
      await check('2_apercu_cours');
      await bench.tap(tester, find.byTooltip('Fermer'));
      bench.cubit.showView(ClassView.students);
      await check('3_eleves');
      await bench.tap(tester, find.text('Kabeya Mwamba Jean'));
      await check('4_apercu_eleve');
      await bench.tap(tester, find.byTooltip('Fermer'));
      bench.cubit.showView(ClassView.upcoming);
      await check('5_avenir');

      bench.cubit.openCourse('c1');
      await check('6_periodes');
      bench.cubit.showCourseTab(CourseTab.trend);
      await check('7_evolution');
      bench.cubit.showCourseTab(CourseTab.students);
      await check('8_signales');

      bench.cubit.openEvaluation('e2', courseId: 'c1');
      await check('9_resultats');
      bench.cubit.showSheetTab(SheetTab.subject);
      await check('a_sujet');
      bench.cubit.showSheetTab(SheetTab.marks);
      await check('b_notes');
      bench.cubit.openEvaluation('e9', courseId: 'c1');
      await tester.pumpAndSettle();
      bench.cubit.showSheetTab(SheetTab.results);
      await check('c_sans_note');

      // Les gestes de la direction, et l'assistant étape par étape.
      when(() => bench.repository.evaluation('e9')).thenAnswer(
        (_) async => Right(ClassEvaluationsWire.evaluation(ceEditable())),
      );
      await bench.cubit.load();
      await check('d_modifiable');
      await bench.tap(tester, find.text('Modifier'));
      await check('e_modifier');
      await bench.tap(tester, find.text('Annuler'));
      bench.cubit.back();
      await check('f_nouvelle');
      await bench.tap(tester, find.text('Nouvelle évaluation'));
      await bench.tap(tester, find.text('7e CTEB B'));
      await check('g_epreuve');
      for (final day in [0, 1]) {
        await bench.tap(tester, ceDay('14 janv').at(day));
      }
      for (final step in ['h_programme', 'i_sujet', 'j_verification']) {
        await bench.tap(tester, find.text('Continuer'));
        await check(step);
      }
      await bench.close(tester);
    });
  }
}
