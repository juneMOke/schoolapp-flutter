import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_wire.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';

import '../../helpers/capture_bench.dart';
import 'class_courses_fixture.dart';

const _at = '2027-01-05T08:00:00Z';

/// Le français arrêté, le reste inchangé.
Map<String, Object?> _stoppedBody({int version = 4}) {
  final body = ccBody();
  (((body['domaines']! as List).first as Map)['cours'] as List)[0] = ccCourse(
    'c1',
    'Français',
    teacher: ccIlunga,
    hours: 2,
    version: version,
    stoppedAt: _at,
  );
  return body;
}

void main() {
  final bench = CcBench();

  setUpAll(CcBench.setUp);

  Finder button(String label) => find.widgetWithText(KubaButton, label);

  void answer(Map<String, Object?> body) => when(
    () => bench.repository.courses(any()),
  ).thenAnswer((_) async => Right(ClassCoursesWire.courses(body)));

  for (final (name, size, scale) in ccFormats) {
    testWidgets('tient en $name', (tester) async {
      Future<void> check(String screen) async {
        expect(tester.takeException(), isNull, reason: '$name $screen');
        await CaptureBench.shoot(tester, 'cs_${name}_$screen');
      }

      bench.serve();
      await bench.show(tester, size: size, scale: scale);
      await bench.tap(tester, find.text('Français'));
      await check('apercu');
      await bench.tap(tester, button('Arrêter'));
      await check('arreter');
      await bench.close(tester);

      bench.serve(body: _stoppedBody());
      await bench.show(tester, size: size, scale: scale);
      await tester.ensureVisible(find.text('Cours arrêtés'));
      await tester.pumpAndSettle();
      await check('arretes');
      await bench.tap(tester, find.text('Français'));
      await check('apercu_arrete');
      await bench.tap(tester, button('Reprendre'));
      await check('reprendre');
      await bench.close(tester);
    });
  }

  testWidgets('arrêter : ce que cela change, puis le panneau', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.text('Français'));
    await bench.tap(tester, button('Arrêter'));
    expect(find.text('2 séances quittent l’emploi du temps'), findsOneWidget);
    expect(
      find.text('M. Ilunga Mpiana garde les notes en lecture'),
      findsOneWidget,
    );

    when(() => bench.repository.setStopped(any(), stopped: true)).thenAnswer((
      _,
    ) async {
      answer(_stoppedBody());
      return Right(ClassCoursesWire.courses(_stoppedBody()).course('c1')!);
    });
    await tester.tap(button('Arrêter le cours'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Français est arrêté, ses notes sont gardées'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(
      find.text('Arrêté le 5 janvier · 5 évaluations gardées'),
      findsOneWidget,
    );
    expect(find.text('2 cours'), findsOneWidget);
    expect(find.byTooltip('Modifier Français'), findsNothing);

    await bench.tap(tester, find.text('À attribuer'));
    expect(find.text('Cours arrêtés'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('un cours arrêté se reprend, il ne se modifie pas', (
    tester,
  ) async {
    bench.serve(body: _stoppedBody());
    await bench.show(tester);
    await bench.tap(tester, find.text('Français'));
    expect(button('Modifier'), findsNothing);
    expect(button('Arrêter'), findsNothing);
    expect(find.text('2 h par semaine'), findsNothing);
    await bench.tap(tester, button('Reprendre'));
    when(() => bench.repository.setStopped(any(), stopped: false)).thenAnswer((
      _,
    ) async {
      answer(ccBody());
      return Right(ClassCoursesWire.courses(ccBody()).course('c1')!);
    });
    await tester.tap(button('Reprendre le cours'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Cours arrêtés'), findsNothing);
    expect(find.text('3 cours'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('clôture en cours : la fenêtre le dit et reste', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.text('Français'));
    await bench.tap(tester, button('Arrêter'));
    when(() => bench.repository.setStopped(any(), stopped: true)).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.unprocessable,
          detailCode: 'CLASS_CLOSURE_RUNNING',
        ),
      ),
    );
    await bench.tap(tester, button('Arrêter le cours'));
    expect(find.textContaining('Une clôture de bulletins'), findsOneWidget);
    expect(find.text('Arrêter Français ?'), findsOneWidget);
    await bench.close(tester);
  });

  for (final (name, body, done) in [
    ('déjà arrêté par un autre : c\'est fait', _stoppedBody(version: 9), true),
    ('modifié par un autre : à refaire', ccBody(), false),
  ]) {
    testWidgets(name, (tester) async {
      bench.serve();
      await bench.show(tester);
      await bench.tap(tester, find.text('Français'));
      await bench.tap(tester, button('Arrêter'));
      answer(body);
      when(() => bench.repository.setStopped(any(), stopped: true)).thenAnswer(
        (_) async => const Left(
          ApiValidationFailure(
            code: ApiErrorCode.unprocessable,
            detailCode: 'COURS_CHANGED',
          ),
        ),
      );
      await tester.tap(button('Arrêter le cours'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.textContaining('est arrêté, ses notes'),
        done ? findsOneWidget : findsNothing,
      );
      expect(
        find.textContaining('modifié par quelqu’un d’autre'),
        done ? findsNothing : findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      await bench.close(tester);
    });
  }

  test('les cours arrêtés ne comptent dans aucune tuile', () {
    final state = ClassCoursesState(
      data: ClassCoursesWire.courses(_stoppedBody()),
    );
    expect(state.stopped.map((c) => c.id), ['c1']);
    expect(state.shown.expand((d) => d.courses).map((ClassCourse c) => c.id), [
      'c2',
      'c3',
    ]);
    expect(state.copyWith(view: CoursesView.toPlace).stopped, isEmpty);
  });
}
