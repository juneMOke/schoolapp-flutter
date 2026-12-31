import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart' hide Evaluation;
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/create_evaluation_request.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_sujet.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/sujet_question.dart';
import 'package:school_app_flutter/features/academics/domain/usecases/suivi/create_evaluations_usecase.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/evaluation_creation_popin.dart';

import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../helpers/capture_bench.dart';
import 'suivi_fixture.dart';

void main() {
  setUpAll(() => CaptureBench.realFonts = true);

  final created = <(String, CreateEvaluationRequest)>[];
  final subjects = <(String, List<SujetQuestion>)>[];
  var failSubject = false;
  var ids = 0;

  final useCase = CreateEvaluationsUseCase(
    create: (coursId, request) async {
      created.add((coursId, request));
      return Right(
        Evaluation(
          id: 'ev-$coursId',
          coursId: coursId,
          type: request.type,
          date: request.date,
          maxPoints: request.maxPoints,
          poids: request.poids ?? 1,
          chapitreIds: request.chapitreIds,
        ),
      );
    },
    saveSujet: (id, {required cadre, required questions}) async {
      if (failSubject) return const Left(StorageFailure('plein'));
      subjects.add((id, questions));
      return Right(EvaluationSujet(cadre: cadre, questions: questions));
    },
    newId: () => 'n${ids++}',
  );

  setUp(() {
    created.clear();
    subjects.clear();
    failSubject = false;
    ids = 0;
  });

  EvaluationPlan plan({int course = 0}) {
    final p = EvaluationPlan(
      course: suiviCourses[course],
      all: suiviCourses,
      today: suiviToday,
      newId: () => 'n${ids++}',
    );
    addTearDown(p.dispose);
    return p;
  }

  group('le plan', () {
    test('propose les classes du même niveau, période en cours choisie', () {
      final p = plan();
      expect(
        [for (final c in p.courses) c.className],
        ['7e CTEB A', '7e CTEB B'],
      );
      expect(p.period?.id, 'p4');
      expect((p.maxPoints, p.weight), (10, 1));
      expect(p.isDirty, isFalse);
      expect(p.testReady, isFalse);
      expect(p.issueOf(p.course), ClassIssue.dateMissing);
    });

    test('un examen prend le semestre ouvert et ses valeurs', () {
      final p = plan()..setType(TypeEvaluation.examen);
      expect((p.period?.id, p.period?.isExam), ('sem2', true));
      expect((p.maxPoints, p.weight), (40, 1));
      expect(p.sujet.maxPoints, 40);
    });

    test('le barème et le sujet gardent le même maximum', () {
      final p = plan();
      p.max.text = '15';
      expect(p.sujet.maxPoints, 15);
      p.sujet
        ..addQuestion()
        ..questions.single.points.text = '12';
      p.sujet.adjustMaxToTotal();
      expect(p.max.text, '12');
    });

    test('la dernière classe ne se décoche pas', () {
      final p = plan()..toggle(suiviCourses[0]);
      expect(p.chosen, hasLength(1));
    });
  });

  group('la création', () {
    EvaluationPlan ready() {
      final p = plan()
        ..toggle(suiviCourses[1])
        ..setDate(suiviCourses[0], DateTime(2026, 6, 11))
        ..setDate(suiviCourses[1], DateTime(2026, 6, 12))
        ..setChapters({'k7a-c1'});
      p.sujet
        ..addQuestion()
        ..questions.single.enonce.text = 'Simplifie 12/18.'
        ..questions.single.points.text = '10';
      return p;
    }

    testWidgets('donne à chaque classe sa date, ses chapitres et sa copie', (
      tester,
    ) async {
      final p = ready();
      await _withL10n(tester, (l10n) async {
        final failure = await useCase(
          p.plan(l10n, draft: true),
          cadre: p.cadre,
          questions: p.sujet.questionValues,
          created: {},
          written: {},
        );
        expect(failure, isNull);
      });
      final (_, first) = created.first;
      final (_, second) = created.last;
      expect(first.chapitreIds, ['k7a-c1']);
      expect(second.chapitreIds, ['k7b-c1']);
      expect(second.date, DateTime.utc(2026, 6, 12));
      expect(first.sourceEvaluationId, isNull);
      expect(second.sourceEvaluationId, 'ev-k7a');
      expect((first.brouillon, first.cadre.remise), (true, null));
      expect(subjects, hasLength(2));
      expect(subjects[0].$2.single.id, isNot(subjects[1].$2.single.id));
      expect(subjects[1].$2.single.enonce, 'Simplifie 12/18.');
    });

    testWidgets('reprend après un échec sans créer deux fois', (tester) async {
      final p = ready();
      final done = <String, String>{};
      final written = <String>{};
      await _withL10n(tester, (l10n) async {
        Future<Failure?> run() => useCase(
          p.plan(l10n, draft: false),
          cadre: p.cadre,
          questions: p.sujet.questionValues,
          created: done,
          written: written,
        );
        failSubject = true;
        expect(await run(), isA<StorageFailure>());
        failSubject = false;
        expect(await run(), isNull);
      });
      expect([for (final c in created) c.$1], ['k7a', 'k7b']);
      expect(subjects, hasLength(2));
    });
  });

  Widget host() => Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => showKubaPopin<CreatedEvaluations>(
            context,
            EvaluationCreationPopin(
              course: suiviCourses[0],
              all: suiviCourses,
              today: suiviToday,
              create: useCase,
              days: (_) async => [
                for (final d in [11, 12, 13, 15]) DateTime.utc(2026, 6, d),
              ],
              newId: () => 'q${ids++}',
            ),
          ),
          child: const Text('ouvrir'),
        ),
      ),
    ),
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final (name, size, scale) in [
    ('tel', const Size(360, 740), 1.0),
    ('tel13', const Size(360, 740), 1.3),
    ('paysage', const Size(740, 360), 1.0),
    ('t7', const Size(600, 960), 1.0),
    ('t10', const Size(800, 1280), 1.0),
    ('poste', const Size(1440, 900), 1.0),
    ('poste13', const Size(1440, 900), 1.3),
  ]) {
    testWidgets('les quatre étapes tiennent en $name', (tester) async {
      await CaptureBench.pump(tester, host(), size: size, textScale: scale);
      await tester.tap(find.text('ouvrir'));
      await settle(tester);

      Future<void> tap(Finder target) async {
        await tester.ensureVisible(target);
        await tester.pump();
        await tester.tap(target);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: name);
      }

      await CaptureBench.shoot(tester, 'as_${name}_1');
      await tap(find.text('Continuer'));
      expect(find.text("Choisissez le jour de l'épreuve."), findsOneWidget);
      await tap(find.text('jeu. 11 juin').first);
      await CaptureBench.shoot(tester, 'as_${name}_1b');
      await tap(find.text('Continuer'));
      await tap(find.text('Les fractions'));
      await CaptureBench.shoot(tester, 'as_${name}_2');
      await tap(find.text('Continuer'));
      await CaptureBench.shoot(tester, 'as_${name}_3');
      await tap(find.text('Continuer'));
      await CaptureBench.shoot(tester, 'as_${name}_4');
      await tap(find.text('Annoncer'));
      expect(find.text('Nouvelle évaluation'), findsNothing);
      expect(created.single.$2.brouillon, isFalse);
    });
  }

  testWidgets('fermer une saisie demande avant de la perdre', (tester) async {
    await CaptureBench.pump(tester, host());
    await tester.tap(find.text('ouvrir'));
    await settle(tester);
    await tester.tap(find.text('Devoir'));
    await settle(tester);
    await tester.tap(find.text('Annuler'));
    await settle(tester);
    expect(find.text('Nouvelle évaluation'), findsOneWidget);
    expect(created, isEmpty);
  });
}

Future<void> _withL10n(
  WidgetTester tester,
  Future<void> Function(AppLocalizations l10n) body,
) async {
  late AppLocalizations l10n;
  await CaptureBench.pump(
    tester,
    Builder(
      builder: (context) {
        l10n = AppLocalizations.of(context)!;
        return const SizedBox();
      },
    ),
  );
  await body(l10n);
}
