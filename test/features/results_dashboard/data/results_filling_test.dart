import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_api.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_cache_dao.dart';
import 'package:school_app_flutter/features/results_dashboard/data/results_dashboard_repository_impl.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_filling_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_school_wire.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:sqflite_common/sqlite_api.dart';

import '../../offline_full_db.dart';
import '../fixtures/results_fixtures.dart';

class _Api extends Mock implements ResultsDashboardApi {}

class _Net extends Mock implements ConnectivityService {}

Response<Object?> _reply(Object? data, {int status = 200, String? etag}) =>
    Response(
      requestOptions: RequestOptions(),
      statusCode: status,
      data: data,
      headers: Headers.fromMap({
        if (etag != null) 'etag': [etag],
      }),
    );

void main() {
  group('décodage', () {
    test('le remplissage : synthèse, niveaux, manques et relance', () {
      final f = ResultsFillingWire.filling(resultsJson('filling'));
      expect(f.stage.code, 'P5');
      expect(f.counts.percent, 86);
      expect((f.classes, f.ready, f.toComplete), (2, 1, 1));
      expect(f.canRemind, isFalse);
      final level = f.levels.single;
      expect(level.countOf(ResultsFillState.late), 1);
      final late = level.lines.first;
      expect(late.missing.map((m) => m.empty), [true, true, false]);
      expect(late.counts.coursesToComplete, 5);
      expect(late.reminder!.teachers, 2);
      // Rien à attendre : pas de pourcentage, et hors des compteurs.
      final none = level.lines.last;
      expect(none.counts.percent, isNull);
      expect(none.state.isCounted, isFalse);
    });

    test('un état inconnu reste neutre, un nombre absent est une erreur', () {
      expect(ResultsFillState.fromWire('NOUVEAU'), ResultsFillState.unknown);
      final raw = resultsJson('filling')! as Map<String, dynamic>;
      (raw['synthese'] as Map<String, dynamic>).remove('attendues');
      expect(
        () => ResultsFillingWire.filling(raw),
        throwsA(isA<FormatException>()),
      );
    });

    test('une classe : un cours sans enseignant n\'a personne à relancer', () {
      final c = ResultsFillingWire.classFilling(resultsJson('class_filling'));
      expect(c.level, '7ème (CTEB)');
      expect(c.byCourse.first.teacherId, isNull);
      expect(c.byCourse.first.studentsWithout.single.nom, 'MBAYA');
      expect(c.byCourse.last.isComplete, isTrue);
      expect(c.byStudent.single.courses, ['Histoire']);
    });

    test('la relance, enseignant par enseignant', () {
      final r = ResultsFillingWire.reminder({
        'le': '2027-04-15T10:12:00Z',
        'resultats': [
          {'teacherId': 't1', 'nom': 'KABWE', 'statut': 'ENVOYEE'},
          {'teacherId': 't2', 'nom': 'ILUNGA', 'statut': 'SANS_NUMERO'},
        ],
      });
      expect(r.countOf(ResultsReminderStatus.sent), 1);
      expect(r.results.last.status, ResultsReminderStatus.noNumber);
    });

    test('la page v2 : bandeau, année, classement, alertes', () {
      final d = ResultsDashboardWire.dashboard(
        resultsJson('dashboard_school_v2'),
      );
      expect(d.ecole!.reussites, 125);
      expect(d.ecole!.remplissage!.ready, 12);
      expect(d.ecole!.comparaison!.tauxDeltaPts, 0);
      expect(d.frises.single.annee!.moyenne, 62.1);
      expect(d.classement.single.classe, '6e C');
      expect(d.chiffresCles.proches, 28);
      expect(d.aSurveiller.classesSousMoyenne!.plusBasse, '5e A');
      expect(d.detail.groupes.first.tauxReussite, 82.1);
      expect(d.evolution.series.first.points!.first.tauxReussite, 78);
    });

    test('un serveur d\'avant la v2 : absent, jamais zéro', () {
      final d = schoolDashboard();
      expect(d.ecole, isNull);
      expect(d.classement, isEmpty);
      expect(d.chiffresCles.reussites, isNull);
      expect(d.frises.single.annee, isNull);
      expect(d.aSurveiller.classesSousMoyenne, isNull);
    });

    test('les cours du périmètre', () {
      final courses = ResultsSchoolWire.courses({
        'cibleKey': 'k',
        'cours': [
          {
            'brancheId': 'b1',
            'libelle': 'Sciences',
            'moyenne': 48.5,
            'tauxReussite': null,
            'classes': 3,
          },
        ],
      });
      expect(courses.single.moyenne, 48.5);
      expect(courses.single.tauxReussite, isNull);
    });
  });

  group('dépôt', () {
    late Database db;
    late _Api api;
    late _Net net;
    late ResultsDashboardRepositoryImpl repository;
    final at = DateTime(2027, 4, 15, 10);

    setUp(() async {
      db = await openFullOfflineDb();
      api = _Api();
      net = _Net();
      when(net.isOnline).thenAnswer((_) async => true);
      repository = ResultsDashboardRepositoryImpl(
        api: api,
        cache: ResultsDashboardCacheDao(db),
        connectivity: net,
        now: () => at,
      );
    });

    tearDown(() => db.close());

    void answer(Response<Object?> response) => when(
      () => api.filling(any(), etag: any(named: 'etag')),
    ).thenAnswer((_) async => response);

    test('hors ligne, le remplissage revient de sa copie, daté', () async {
      answer(_reply(resultsJson('filling'), etag: '"v1"'));
      await repository.filling('ay', ResultsQuestion.opening);
      when(net.isOnline).thenAnswer((_) async => false);

      final copy = await repository.filling('ay', ResultsQuestion.opening);
      expect(copy.getOrElse(() => throw 'copie').cachedAt, at);

      // La copie du remplissage n'est pas celle de la page.
      final page = await repository.dashboard('ay', ResultsQuestion.opening);
      expect(page.fold((f) => f, (_) => null), isA<NetworkFailure>());
    });

    test('la copie se lit sans demander au serveur', () async {
      expect(await repository.lastFilling('ay', ResultsQuestion.opening), null);
      answer(_reply(resultsJson('filling'), etag: '"v1"'));
      await repository.filling('ay', ResultsQuestion.opening);

      final copy = await repository.lastFilling('ay', ResultsQuestion.opening);
      expect(copy?.cachedAt, at);
      verify(() => api.filling(any(), etag: any(named: 'etag'))).called(1);
    });

    test('un 304 reprend la copie, sans la dater comme hors ligne', () async {
      answer(_reply(resultsJson('filling'), etag: '"v1"'));
      await repository.filling('ay', ResultsQuestion.opening);
      answer(_reply(null, status: 304));

      final again = await repository.filling('ay', ResultsQuestion.opening);
      final value = again.getOrElse(() => throw '304');
      expect(value.ready, 1);
      expect(value.cachedAt, isNull);
      verify(() => api.filling(any(), etag: '"v1"')).called(1);
    });

    test('un 403 ne se replie jamais sur la copie', () async {
      answer(_reply(resultsJson('filling')));
      await repository.filling('ay', ResultsQuestion.opening);
      when(() => api.filling(any(), etag: any(named: 'etag'))).thenThrow(
        DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.badResponse,
          response: _reply(null, status: 403),
        ),
      );
      final refused = await repository.filling('ay', ResultsQuestion.opening);
      expect(refused.isLeft(), isTrue);
    });

    test('relancer : sans choix, la liste n\'est pas envoyée', () async {
      when(
        () => api.remind(any()),
      ).thenAnswer((_) async => {'le': null, 'resultats': <Object?>[]});
      await repository.remind(classroomId: 'c', cibleKey: 'k', gesteId: 'g');
      final body =
          verify(() => api.remind(captureAny())).captured.single as Map;
      expect(body, {'gesteId': 'g', 'classroomId': 'c', 'cibleKey': 'k'});
    });

    test('« sans examen » s\'annule par la même route', () async {
      when(() => api.withoutExam(any(), any())).thenAnswer((_) async {});
      await repository.restoreExam(
        const ResultsMissingExam(
          coursId: 'k1',
          libelle: 'Dessin',
          periodeScolaireId: 'p3',
        ),
      );
      expect(
        verify(() => api.withoutExam('k1', captureAny())).captured.single,
        {'periodeScolaireId': 'p3', 'sansExamen': false},
      );
    });

    test(
      '« sans examen » : la période du serveur, le motif s\'il existe',
      () async {
        const exam = ResultsMissingExam(
          coursId: 'k1',
          libelle: 'Dessin',
          periodeScolaireId: 'p3',
        );
        when(() => api.withoutExam(any(), any())).thenAnswer((_) async {});
        await repository.declareWithoutExam(exam, motif: '  ');
        await repository.declareWithoutExam(exam, motif: ' Pas d\'épreuve ');
        final bodies = verify(
          () => api.withoutExam('k1', captureAny()),
        ).captured;
        expect(bodies, [
          {'periodeScolaireId': 'p3', 'sansExamen': true},
          {
            'periodeScolaireId': 'p3',
            'sansExamen': true,
            'motif': 'Pas d\'épreuve',
          },
        ]);
      },
    );

    test('hors ligne, relancer ne tente rien', () async {
      when(net.isOnline).thenAnswer((_) async => false);
      final refused = await repository.remind(
        classroomId: 'c',
        cibleKey: 'k',
        gesteId: 'g',
      );
      expect(refused.fold((f) => f, (_) => null), isA<NetworkFailure>());
      verifyNever(() => api.remind(any()));
    });
  });
}
