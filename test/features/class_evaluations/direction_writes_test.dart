import 'package:dartz/dartz.dart' show Left, Right;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/direction_touch.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_fiche.dart';
import 'package:school_app_flutter/features/academics/domain/entities/sujet/evaluation_cadre.dart';
import 'package:school_app_flutter/features/class_evaluations/data/class_evaluations_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/data/evaluation_writes_wire.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_sheet.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/evaluation_writes.dart';

import 'class_evaluations_fixture.dart';

EvaluationSheet _sheet({
  bool draft = false,
  bool subject = true,
  int version = 4,
}) => ClassEvaluationsWire.evaluation(
  ceEditable(draft: draft, subject: subject, version: version),
);

Failure _refused(String code, [Map<String, dynamic>? details]) =>
    ApiValidationFailure(
      code: ApiErrorCode.values.first,
      detailCode: code,
      details: details,
    );

void main() {
  final bench = CeBench();

  setUpAll(() {
    registerFallbackValue(<NewEvaluation>[]);
    registerFallbackValue(_sheet());
    final EvaluationChange change = (
      fiche: _FakeFiche(),
      cadre: _FakeCadre(),
      maxPoints: 1,
      questions: const [],
    );
    registerFallbackValue(change);
  });

  group('préparation', () {
    test('les classes, leurs périodes ouvertes et leurs jours', () {
      final p = EvaluationWritesWire.preparation(cePreparation());
      expect(p.today, DateTime(2027, 1, 12));
      expect(p.courses.map((c) => c.coursId), ['c1', 'c2']);
      final course = p.courses.first;
      expect(course.isParallelTo(p.courses.last), isTrue);
      expect(course.periods.map((x) => (x.id, x.isExam, x.ordre)), [
        ('p2', false, 2),
        ('s1', true, 1),
      ]);
      expect(course.currentOn(p.today)?.id, 'p2');
      expect(course.detail.chapitresDisponibles.first.titre, 'Équations');
      expect(p.days['c1']!.first, DateTime.utc(2027, 1, 14));
      // Le semestre clôturé compte : un examen se nomme « Semestre 1 ».
      expect(course.detail.periodes, hasLength(2));
    });

    test('sans le cours demandé, rien ne s’ouvre', () {
      final body = cePreparation();
      ((body['cours'] as List).first as Map).remove('branche');
      expect(
        () => EvaluationWritesWire.preparation(body),
        throwsFormatException,
      );
    });
  });

  test('le dernier geste de la direction se lit, inconnu il se tait', () {
    final touch = _sheet().direction!;
    expect(
      (touch.gesture, touch.by),
      (DirectionGesture.created, 'Mbuyi Kalala'),
    );
    expect(
      DirectionTouch.fromJson({'geste': 'X', 'le': '2027-01-10T08:00:00Z'}),
      isNull,
    );
  });

  testWidgets('sans le droit, tout reste en lecture', (tester) async {
    bench.serve();
    when(
      () => bench.repository.evaluation('e9'),
    ).thenAnswer((_) async => Right(_sheet()));
    await bench.show(tester);
    bench.cubit.openCourse('c1');
    await tester.pumpAndSettle();
    expect(find.text('Nouvelle évaluation'), findsNothing);
    bench.cubit.openEvaluation('e9', courseId: 'c1');
    await tester.pumpAndSettle();
    expect(find.text('Modifier'), findsNothing);
    expect(find.text('Repasser en brouillon'), findsNothing);
    expect(
      find.text('Mbuyi Kalala a créé cette évaluation le 10 janvier 2027.'),
      findsOneWidget,
    );
    await bench.close(tester);
  });

  testWidgets('une évaluation notée ne se modifie plus', (tester) async {
    bench.serve();
    await bench.show(tester, manage: true);
    bench.cubit.openEvaluation('e2', courseId: 'c1');
    await tester.pumpAndSettle();
    expect(find.text('Modifier'), findsNothing);
    await bench.close(tester);
  });

  Future<void> openWizard(WidgetTester tester) async {
    await bench.show(tester, manage: true);
    bench.cubit.openCourse('c1');
    await tester.pumpAndSettle();
    await bench.tap(tester, find.text('Nouvelle évaluation'));
  }

  Future<void> toReview(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await bench.tap(tester, find.text('Continuer'));
    }
  }

  testWidgets('un brouillon pour deux classes part en une fois', (
    tester,
  ) async {
    bench.serve();
    when(
      () => bench.repository.create(any()),
    ).thenAnswer((_) async => Right([_sheet(), _sheet()]));
    await openWizard(tester);
    await bench.tap(tester, find.text('7e CTEB B'));
    await bench.tap(tester, ceDay('14 janv').at(0));
    await bench.tap(tester, ceDay('19 janv').at(1));
    await toReview(tester);
    await bench.tap(tester, find.text('Garder en brouillon'));

    final sent =
        verify(() => bench.repository.create(captureAny())).captured.single
            as List<NewEvaluation>;
    final body = EvaluationWritesWire.creation(sent)['evaluations']! as List;
    expect(body.map((e) => (e as Map)['coursId']), ['c1', 'c2']);
    final first = (body.first as Map)['evaluation'] as Map;
    final second = (body.last as Map)['evaluation'] as Map;
    expect(first['date'], '2027-01-14');
    expect(first['brouillon'], isTrue);
    expect(first['sousPeriodeId'], 'p2');
    expect(second['date'], '2027-01-19');
    expect(second['sourceEvaluationId'], first['id']);
    expect(find.textContaining('2 brouillons créés'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('annoncer demande un sujet', (tester) async {
    bench.serve();
    await openWizard(tester);
    await bench.tap(tester, ceDay('14 janv'));
    await toReview(tester);
    await bench.tap(tester, find.text('Annoncer'));
    expect(
      find.text("Complétez d'abord le sujet, puis annoncez."),
      findsOneWidget,
    );
    verifyNever(() => bench.repository.create(any()));
    await bench.close(tester);
  });

  testWidgets('sans réponse, le même envoi repart, puis s’ouvre', (
    tester,
  ) async {
    bench.serve();
    when(
      () => bench.repository.create(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    await openWizard(tester);
    await bench.tap(tester, ceDay('14 janv'));
    await toReview(tester);
    await bench.tap(tester, find.text('Garder en brouillon'));
    expect(find.textContaining('on ne sait pas'), findsOneWidget);
    expect(find.text('Garder en brouillon'), findsNothing);

    when(
      () => bench.repository.create(any()),
    ).thenAnswer((_) async => Right([_sheet(draft: true)]));
    await bench.tap(tester, find.text('Réessayer'));
    final sent = verify(
      () => bench.repository.create(captureAny()),
    ).captured.cast<List<NewEvaluation>>();
    expect(sent, hasLength(2));
    expect(identical(sent.first, sent.last), isTrue);
    expect(bench.cubit.state.evaluationId, sent.last.single.id);
    await bench.close(tester);
  });

  testWidgets('un refus nomme la classe et laisse corriger', (tester) async {
    bench.serve();
    when(() => bench.repository.create(any())).thenAnswer(
      (_) async => Left(_refused('PERIOD_CLOSED', {'coursId': 'c2'})),
    );
    await openWizard(tester);
    await bench.tap(tester, find.text('7e CTEB B'));
    await bench.tap(tester, ceDay('14 janv').at(0));
    await bench.tap(tester, ceDay('14 janv').at(1));
    await toReview(tester);
    await bench.tap(tester, find.text('Garder en brouillon'));
    expect(
      find.text('Refusé pour 7e CTEB B : la période est clôturée.'),
      findsOneWidget,
    );
    expect(find.text('Garder en brouillon'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('modifier renvoie la fiche et le sujet entiers', (tester) async {
    bench.serve();
    when(
      () => bench.repository.evaluation('e9'),
    ).thenAnswer((_) async => Right(_sheet()));
    when(
      () => bench.repository.save(any(), any()),
    ).thenAnswer((_) async => Right(_sheet(version: 5)));
    await bench.show(tester, manage: true);
    bench.cubit.openEvaluation('e9', courseId: 'c1');
    await tester.pumpAndSettle();
    await bench.tap(tester, find.text('Modifier'));
    await bench.tap(tester, ceDay('21 janv'));
    await toReview(tester);
    await bench.tap(tester, find.text('Enregistrer'));

    final sent = verify(
      () => bench.repository.save(captureAny(), captureAny()),
    ).captured;
    final body = EvaluationWritesWire.change(
      (sent.first as EvaluationSheet).version,
      sent.last as EvaluationChange,
    );
    expect(body, {
      'version': 4,
      'type': 'DEVOIR',
      'date': '2027-01-21',
      'poids': 1,
      'sousPeriodeId': 'p2',
      'periodeScolaireId': null,
      'titre': 'Devoir 2',
      'chapitreIds': ['h1-c1'],
      'dureeMinutes': 30,
      'programme': ['Équations du premier degré'],
      'consignes': 'Calculatrice interdite.',
      'maxPoints': 20.0,
      'questions': [
        {
          'id': 'q1',
          'ordre': 1,
          'enonce': 'Résoudre.',
          'points': 20.0,
          'reponseAttendue': null,
        },
      ],
      'heureLimite': '18:00',
      'modeRemise': 'EN_LIGNE',
      'depotTardifPermis': true,
    });
    expect(bench.cubit.state.sheetLevel.data!.version, 5);
    await bench.close(tester);
  });

  group('annoncer et repasser en brouillon', () {
    Future<void> open(WidgetTester tester, EvaluationSheet sheet) async {
      bench.serve();
      when(
        () => bench.repository.evaluation('e9'),
      ).thenAnswer((_) async => Right(sheet));
      await bench.show(tester, manage: true);
      bench.cubit.openEvaluation('e9', courseId: 'c1');
      await tester.pumpAndSettle();
    }

    testWidgets('un brouillon sans sujet reste un brouillon', (tester) async {
      await open(tester, _sheet(draft: true, subject: false));
      await bench.tap(tester, find.text('Annoncer'));
      expect(find.textContaining("Complétez d'abord"), findsOneWidget);
      await bench.close(tester);
    });

    testWidgets('annoncer, puis repasser en brouillon', (tester) async {
      await open(tester, _sheet(draft: true));
      when(
        () => bench.repository.announce(any(), announced: true),
      ).thenAnswer((_) async => Right(_sheet(version: 5)));
      when(
        () => bench.repository.announce(any(), announced: false),
      ).thenAnswer((_) async => Right(_sheet(draft: true, version: 6)));
      await bench.tap(tester, find.text('Annoncer'));
      expect(find.text('Évaluation annoncée aux parents'), findsOneWidget);
      await bench.tap(tester, find.text('Repasser en brouillon'));
      expect(bench.cubit.state.sheetLevel.data!.line.draft, isTrue);
      await bench.close(tester);
    });

    testWidgets('dépassée par un autre geste, l’évaluation se relit', (
      tester,
    ) async {
      await open(tester, _sheet());
      when(
        () => bench.repository.announce(any(), announced: false),
      ).thenAnswer((_) async => Left(_refused('EVALUATION_CHANGED')));
      await bench.tap(tester, find.text('Repasser en brouillon'));
      expect(find.textContaining('a changé entre-temps'), findsOneWidget);
      verify(() => bench.repository.evaluation('e9')).called(2);
      await bench.close(tester);
    });
  });
}

class _FakeFiche extends Fake implements EvaluationFiche {}

class _FakeCadre extends Fake implements EvaluationCadre {}
