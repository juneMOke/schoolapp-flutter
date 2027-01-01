import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/class_courses/data/class_courses_wire.dart';
import 'package:school_app_flutter/features/class_courses/presentation/cubit/class_courses_cubit.dart';

import '../../helpers/capture_bench.dart';
import 'class_courses_fixture.dart';

void main() {
  final bench = CcBench();

  setUpAll(CcBench.setUp);

  VoidCallback? saveButton(WidgetTester tester) => tester
      .widget<KubaButton>(find.widgetWithText(KubaButton, 'Enregistrer'))
      .onPressed;

  for (final (name, size, scale) in ccFormats) {
    testWidgets('tient en $name', (tester) async {
      Future<void> check(String screen) async {
        expect(tester.takeException(), isNull, reason: '$name $screen');
        await CaptureBench.shoot(tester, 'cc_${name}_$screen');
      }

      bench.serve();
      await bench.show(tester, size: size, scale: scale);
      await check('tous');
      await bench.tap(tester, find.text('Français'));
      await check('apercu');
      await bench.tap(tester, find.widgetWithText(KubaButton, 'Modifier'));
      await bench.tap(tester, find.text('Mme Nsimba Kiese'));
      await check('modifier');
      await bench.close(tester);

      bench
        ..serve()
        ..cubit.show(CoursesView.toPlace);
      await bench.show(tester, size: size, scale: scale);
      await check('placer');
      await bench.close(tester);

      bench.serve(
        body: {
          'classe': {'id': 'k1', 'nom': '7e CTEB A', 'sansGrille': true},
          'domaines': <Object>[],
        },
      );
      await bench.show(tester, size: size, scale: scale);
      await check('vide');
      await bench.close(tester);
    });
  }

  testWidgets('la liste suit le bulletin, les tuiles filtrent', (tester) async {
    bench.serve();
    await bench.show(tester);
    expect(find.text('3 cours'), findsOneWidget);
    expect(find.text('5 h par semaine'), findsOneWidget);
    expect(find.text('5 heures'), findsOneWidget);
    expect(find.text('Toutes placées'), findsOneWidget);
    expect(find.text('1 placée sur 3'), findsOneWidget);
    expect(find.text('Heures à fixer'), findsOneWidget);
    expect(find.text('Sans examen'), findsOneWidget);

    await bench.tap(tester, find.text('Heures à placer'));
    expect(find.text('Français'), findsNothing);
    expect(find.text('Anglais'), findsOneWidget);
    expect(find.text('Algèbre'), findsOneWidget);

    await bench.tap(tester, find.text('sans enseignant'));
    expect(find.text('Anglais'), findsOneWidget);
    expect(find.text('Algèbre'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('changer de niveau ouvre sa première classe', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.text('8e CTEB'));
    verify(() => bench.repository.courses('k3')).called(1);
    expect(bench.cubit.state.classroomId, 'k3');
    await bench.close(tester);
  });

  testWidgets('l\'aperçu suit l\'ordre de la liste', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.text('Français'));
    expect(find.text('1 sur 3'), findsOneWidget);
    expect(find.text('Lun 09:10'), findsOneWidget);
    expect(find.text('10 h par semaine dans l’école'), findsOneWidget);
    await bench.tap(tester, find.byTooltip('Cours suivant'));
    expect(find.text('2 sur 3'), findsOneWidget);
    expect(find.text('Aucun enseignant pour ce cours.'), findsOneWidget);
    await bench.tap(tester, find.text('Attribuer'));
    expect(find.text('Modifier Anglais'), findsOneWidget);
    expect(bench.cubit.state.courseId, isNull);
    await bench.close(tester);
  });

  testWidgets('enregistrer un enseignant et des heures en un geste', (
    tester,
  ) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.byTooltip('Modifier Français'));
    expect(saveButton(tester), isNull);

    await bench.tap(tester, find.byTooltip('Une heure de moins'));
    expect(
      find.textContaining('2 séances sont déjà dans l’emploi du temps'),
      findsOneWidget,
    );
    await bench.tap(tester, find.text('Mme Nsimba Kiese'));
    expect(
      find.textContaining('Mme Nsimba Kiese a déjà cours ailleurs : Lun 09:10'),
      findsOneWidget,
    );

    when(
      () => bench.repository.assign(
        any(),
        teacherId: any(named: 'teacherId'),
        hours: any(named: 'hours'),
      ),
    ).thenAnswer(
      (_) async => Right(
        ClassCoursesWire.course(
          ccCourse(
            'c1',
            'Français',
            version: 4,
            hours: 1,
            teacher: {'id': 't3', 'nom': 'Nsimba Kiese', 'sexe': 'F'},
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(KubaButton, 'Enregistrer'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Français passe à Mme Nsimba Kiese'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Modifier Français'), findsNothing);
    expect(bench.cubit.state.savedId, 'c1');
    final sent =
        verify(
              () => bench.repository.assign(
                captureAny(),
                teacherId: 't3',
                hours: 1,
              ),
            ).captured.single
            as dynamic;
    expect(sent.version, 3);
    await bench.close(tester);
  });

  testWidgets('« Choisir plus tard » retire l\'enseignant', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.byTooltip('Modifier Français'));
    await bench.tap(tester, find.text('Choisir plus tard'));
    when(
      () => bench.repository.assign(any(), teacherId: null, hours: 2),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    await bench.tap(tester, find.widgetWithText(KubaButton, 'Enregistrer'));
    // La fenêtre garde la saisie et dit pourquoi.
    expect(find.textContaining('Pas de connexion'), findsOneWidget);
    expect(saveButton(tester), isNotNull);
    await bench.close(tester);
  });

  testWidgets('modifié par un autre : ses valeurs reviennent', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.byTooltip('Modifier Français'));
    await bench.tap(tester, find.byTooltip('Une heure de plus'));
    final body = ccBody();
    ((body['domaines']! as List).first as Map)['cours'] = [
      ccCourse('c1', 'Français', version: 9, hours: 7),
    ];
    when(
      () => bench.repository.courses(any()),
    ).thenAnswer((_) async => Right(ClassCoursesWire.courses(body)));
    when(
      () => bench.repository.assign(any(), teacherId: 't1', hours: 3),
    ).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.unprocessable,
          detailCode: 'COURS_CHANGED',
        ),
      ),
    );
    await bench.tap(tester, find.widgetWithText(KubaButton, 'Enregistrer'));
    expect(
      find.textContaining('modifié par quelqu’un d’autre'),
      findsOneWidget,
    );
    expect(find.text('7 h'), findsWidgets);
    expect(saveButton(tester), isNull);
    await bench.close(tester);
  });

  testWidgets('tous les enseignants, et la recherche', (tester) async {
    bench.serve();
    await bench.show(tester);
    await bench.tap(tester, find.byTooltip('Modifier Français'));
    expect(find.text('Mme Banza Mujinga'), findsNothing);
    await bench.tap(tester, find.text('Voir les 4 enseignants'));
    expect(find.text('Mme Banza Mujinga'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'biologie');
    await tester.pumpAndSettle();
    expect(find.text('Mme Banza Mujinga'), findsOneWidget);
    expect(find.text('Mme Nsimba Kiese'), findsNothing);
    await bench.close(tester);
  });
}
