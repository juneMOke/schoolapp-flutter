import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_closure.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/repositories/results_dashboard_repository.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';

import 'package:school_app_flutter/features/results_dashboard/data/wire/results_dashboard_wire.dart';
import '../fixtures/results_fixtures.dart';

class _Repo extends Mock implements ResultsDashboardRepository {
  /// La copie gardée sur l'appareil : aucune par défaut.
  ResultsDashboard? copy;

  @override
  Future<ResultsDashboard?> lastDashboard(String year, ResultsQuestion q) =>
      Future.value(copy);
}

ApiValidationFailure _refusal(String code, [Map<String, dynamic>? details]) =>
    ApiValidationFailure(
      code: ApiErrorCode.businessRule,
      detailCode: code,
      details: details,
    );

void main() {
  late _Repo repo;

  setUpAll(() => registerFallbackValue(ResultsQuestion.opening));
  setUp(() => repo = _Repo());

  group('ResultsDashboardCubit', () {
    test('cible non offerte : rejoue une fois sur le défaut du serveur, '
        'au périmètre demandé', () async {
      const asked = ResultsQuestion(
        cibleKey: 'TRIMESTER:SOUS_PERIODE:4',
        scope: ResultsScope.level,
        scopeId: 'l-1',
      );
      when(() => repo.dashboard('ay-1', asked)).thenAnswer(
        (_) async =>
            Left(_refusal('CIBLE_NOT_OFFERED', {'defaultCibleKey': 'ANNEE'})),
      );
      when(
        () => repo.dashboard('ay-1', asked.withCible('ANNEE')),
      ).thenAnswer((_) async => Right(schoolDashboard()));

      final cubit = ResultsDashboardCubit(repo);
      await cubit.load('ay-1', asked);

      expect(cubit.state.status, ResultsDashboardStatus.success);
      expect(cubit.state.corrected, isTrue);
      expect(cubit.state.question, asked.withCible('ANNEE'));
    });

    test('rythme mixte : le défaut nomme aussi le périmètre', () async {
      when(() => repo.dashboard('ay-1', ResultsQuestion.opening)).thenAnswer(
        (_) async => Left(
          _refusal('CIBLE_NOT_OFFERED', {
            'defaultCibleKey': 'TRIMESTER:SOUS_PERIODE:4',
            'defaultScope': 'CYCLE',
            'defaultScopeId': 'c-1',
          }),
        ),
      );
      const fallback = ResultsQuestion(
        cibleKey: 'TRIMESTER:SOUS_PERIODE:4',
        scope: ResultsScope.cycle,
        scopeId: 'c-1',
      );
      when(
        () => repo.dashboard('ay-1', fallback),
      ).thenAnswer((_) async => Right(schoolDashboard()));

      final cubit = ResultsDashboardCubit(repo);
      await cubit.load('ay-1', ResultsQuestion.opening);

      expect(cubit.state.question, fallback);
    });

    test(
      'rythme mixte : le cycle servi d’emblée devient la question',
      () async {
        final json = Map<String, dynamic>.from(
          resultsJson('dashboard_school_v2') as Map,
        );
        json['entete'] = {
          ...Map<String, dynamic>.from(json['entete'] as Map),
          'scope': 'CYCLE',
          'scopeId': 'c-1',
        };
        final served = ResultsDashboardWire.dashboard(json);
        when(
          () => repo.dashboard('ay-1', ResultsQuestion.opening),
        ).thenAnswer((_) async => Right(served));

        final cubit = ResultsDashboardCubit(repo);
        await cubit.load('ay-1', ResultsQuestion.opening);

        expect(cubit.state.question, served.entete.question);
        expect(cubit.state.question.scopeId, 'c-1');
        expect(cubit.state.corrected, isTrue);
        verify(() => repo.dashboard(any(), any())).called(1);
        expect(
          ResultsQuestion.opening.toQuery('ay-1')['repli'],
          ResultsQuestion.firstCycleFallback,
        );
        expect(
          cubit.state.question.toQuery('ay-1').containsKey('repli'),
          isFalse,
        );
      },
    );

    test(
      'la copie s’affiche d’abord, datée, puis le serveur la remplace',
      () async {
        final at = DateTime(2027, 4, 15, 9, 12);
        repo.copy = schoolDashboard().cached(at);
        when(
          () => repo.dashboard('ay-1', ResultsQuestion.opening),
        ).thenAnswer((_) async => Right(schoolDashboard()));
        final cubit = ResultsDashboardCubit(repo);
        final seen = <(ResultsDashboardStatus, DateTime?, bool)>[];
        final sub = cubit.stream.listen(
          (s) =>
              seen.add((s.status, s.dashboard?.cachedAt, s.dashboard != null)),
        );
        await cubit.load('ay-1', ResultsQuestion.opening);
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        expect(seen, [
          (ResultsDashboardStatus.loading, null, false),
          (ResultsDashboardStatus.loading, at, true),
          (ResultsDashboardStatus.success, null, true),
        ]);

        // Actualiser ne remplace jamais des chiffres frais par une copie.
        cubit.stream.listen((s) => expect(s.dashboard?.cachedAt, isNull));
        await cubit.retry();
      },
    );

    test('un refus du serveur efface la copie montrée en attendant', () async {
      repo.copy = schoolDashboard().cached(DateTime(2027));
      when(
        () => repo.dashboard(any(), any()),
      ).thenAnswer((_) async => const Left(ServerFailure('panne')));
      final cubit = ResultsDashboardCubit(repo);
      await cubit.load('ay-1', ResultsQuestion.opening);

      expect(cubit.state.status, ResultsDashboardStatus.failure);
      expect(cubit.state.dashboard, isNull);
    });

    test('jamais en boucle : un second refus est une erreur', () async {
      when(() => repo.dashboard(any(), any())).thenAnswer(
        (_) async =>
            Left(_refusal('CIBLE_NOT_OFFERED', {'defaultCibleKey': 'ANNEE'})),
      );
      final cubit = ResultsDashboardCubit(repo);
      await cubit.load('ay-1', ResultsQuestion.opening);

      expect(cubit.state.status, ResultsDashboardStatus.failure);
      verify(() => repo.dashboard(any(), any())).called(2);
    });

    test('une réponse périmée est jetée', () async {
      const first = ResultsQuestion(cibleKey: 'ANNEE');
      const second = ResultsQuestion(cibleKey: 'TRIMESTER:SOUS_PERIODE:4');
      when(() => repo.dashboard('ay-1', first)).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Right(mixedDashboard());
      });
      when(
        () => repo.dashboard('ay-1', second),
      ).thenAnswer((_) async => Right(schoolDashboard()));

      final cubit = ResultsDashboardCubit(repo);
      final slow = cubit.load('ay-1', first);
      await cubit.load('ay-1', second);
      await slow;

      expect(cubit.state.dashboard!.entete.rythmesMixtes, isFalse);
    });
  });

  group('SchoolClosingCubit', () {
    test(
      'nombre d’élèves sans note périmé : le nouveau compte est rendu',
      () async {
        when(
          () => repo.close(
            academicYearId: any(named: 'academicYearId'),
            cibleKey: any(named: 'cibleKey'),
            elevesSansNoteVus: any(named: 'elevesSansNoteVus'),
            gesteId: any(named: 'gesteId'),
          ),
        ).thenAnswer(
          (_) async =>
              Left(_refusal('CLOSURE_PREVIEW_STALE', {'elevesSansNote': 14})),
        );
        final cubit = SchoolClosingCubit(repo);
        await cubit.launch(
          academicYearId: 'ay-1',
          cibleKey: 'TRIMESTER:SOUS_PERIODE:5',
          code: 'P5',
          elevesSansNoteVus: 12,
          gesteId: 'g-1',
        );

        expect(cubit.state.status, SchoolClosingStatus.failure);
        expect(cubit.state.failure, SchoolClosingFailure.previewStale);
        expect(cubit.state.elevesSansNote, 14);
      },
    );

    test('suit la tâche au rythme du serveur jusqu’à son terme', () async {
      final fixture = closureTask();
      // Un Retry-After court : le suivi relit après lui, pas avant.
      final running = ResultsClosureTask(
        id: fixture.id,
        cibleKey: fixture.cibleKey,
        statut: ResultsTaskStatut.enCours,
        classes: 18,
        faites: 14,
        relance: const Duration(milliseconds: 5),
      );
      final done = ResultsClosureTask(
        id: fixture.id,
        cibleKey: fixture.cibleKey,
        statut: ResultsTaskStatut.terminee,
        classes: 18,
        faites: 18,
      );
      when(
        () => repo.close(
          academicYearId: any(named: 'academicYearId'),
          cibleKey: any(named: 'cibleKey'),
          elevesSansNoteVus: any(named: 'elevesSansNoteVus'),
          gesteId: any(named: 'gesteId'),
        ),
      ).thenAnswer((_) async => Right(running));
      when(
        () => repo.closureTask(fixture.id),
      ).thenAnswer((_) async => Right(done));

      final cubit = SchoolClosingCubit(repo);
      await cubit.launch(
        academicYearId: 'ay-1',
        cibleKey: 'TRIMESTER:SOUS_PERIODE:5',
        code: 'P5',
        elevesSansNoteVus: 12,
        gesteId: 'g-1',
      );
      expect(cubit.state.status, SchoolClosingStatus.running);

      await cubit.stream.firstWhere(
        (s) => s.status == SchoolClosingStatus.done,
      );
      expect(cubit.state.task!.faites, 18);
      await cubit.close();
    });
  });

  group('ResultsClosureCubit', () {
    test('réouverture refusée : bulletin publié', () async {
      when(
        () => repo.closureBoard('ay-1'),
      ).thenAnswer((_) async => Right(closureBoard()));
      when(
        () => repo.reopen(
          academicYearId: any(named: 'academicYearId'),
          cibleKey: any(named: 'cibleKey'),
          motif: any(named: 'motif'),
          gesteId: any(named: 'gesteId'),
        ),
      ).thenAnswer((_) async => Left(_refusal('BULLETIN_PUBLISHED')));

      final cubit = ResultsClosureCubit(repo);
      await cubit.load('ay-1');
      final ok = await cubit.reopen(
        cibleKey: 'TRIMESTER:SOUS_PERIODE:4',
        code: 'P4',
        motif: 'Erreur de saisie',
        gesteId: 'g-2',
      );

      expect(ok, isFalse);
      expect(cubit.state.reopenFailure, ResultsReopenFailure.published);
      expect(cubit.state.board, isNotNull);
    });

    group('réponse perdue', () {
      late _Repo repo;
      setUp(() {
        repo = _Repo();
        when(
          () => repo.reopen(
            academicYearId: any(named: 'academicYearId'),
            cibleKey: any(named: 'cibleKey'),
            motif: any(named: 'motif'),
            gesteId: any(named: 'gesteId'),
          ),
        ).thenAnswer((_) async => const Left(NetworkFailure('coupé')));
      });

      Future<bool> reopen(ResultsClosureCubit cubit, String key) =>
          cubit.reopen(
            cibleKey: key,
            code: 'P4',
            motif: 'Erreur de saisie',
            gesteId: 'g-3',
          );

      test('le serveur a rouvert quand même : c\'est fait', () async {
        when(
          () => repo.closureBoard('ay-1'),
        ).thenAnswer((_) async => Right(closureBoard()));
        final cubit = ResultsClosureCubit(repo);
        await cubit.load('ay-1');
        when(
          () => repo.closureBoard('ay-1'),
        ).thenAnswer((_) async => const Right(ResultsClosureBoard()));

        expect(await reopen(cubit, 'TRIMESTER:SOUS_PERIODE:4'), isTrue);
        expect(cubit.state.reopen, ResultsReopenStatus.done);
        expect(cubit.state.board, const ResultsClosureBoard());
      });

      test('toujours close : l\'échec se dit, la page reste', () async {
        when(
          () => repo.closureBoard('ay-1'),
        ).thenAnswer((_) async => Right(closureBoard()));
        final cubit = ResultsClosureCubit(repo);
        await cubit.load('ay-1');
        final key = cubit.state.board!.lignes
            .firstWhere((l) => l.rouvrable != null)
            .rouvrable!
            .cibleKey;

        expect(await reopen(cubit, key), isFalse);
        expect(cubit.state.reopenFailure, ResultsReopenFailure.network);
        expect(cubit.state.board, isNotNull);
      });
    });
  });
}
