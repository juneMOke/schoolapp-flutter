import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/palmares/domain/repositories/palmares_repository.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_mixed_frises.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_frise.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';

class _MockPalmares extends Mock implements PalmaresRepository {}

void main() {
  late _MockPalmares repository;
  const refused = ApiValidationFailure(
    code: ApiErrorCode.businessRule,
    detailCode: 'CIBLE_NOT_OFFERED',
    details: {
      'defaultScope': 'CYCLE',
      'defaultScopeId': 'primaire',
      'defaultCibleKey': 'TRIMESTER:SOUS_PERIODE:1',
    },
  );

  setUp(() => repository = _MockPalmares());

  test('rythmes mixtes : la frise se redemande sur l’année de l’école, une '
      'seule fois', () async {
    final asked = <ResultsQuestion>[];
    when(
      () => repository.proclamation('y', ResultsQuestion.opening),
    ).thenAnswer((_) async {
      asked.add(ResultsQuestion.opening);
      return const Left(refused);
    });
    when(
      () => repository.proclamation('y', ResultsQuestion.schoolYear),
    ).thenAnswer((_) async {
      asked.add(ResultsQuestion.schoolYear);
      return const Left(refused);
    });
    final cubit = DocumentsFriseCubit(repository);
    addTearDown(cubit.close);

    await cubit.load('y');

    expect(asked, [ResultsQuestion.opening, ResultsQuestion.schoolYear]);
    expect(cubit.state.failure, refused);
  });

  test('les étapes commencées s’impriment, celles à venir non', () {
    const closed = ResultsFrise(
      rythme: ResultsRythme.trimester,
      uniteCloture: 'PERIODE',
      groupes: [
        ResultsFriseGroup(
          cibleKey: 'T1',
          cases: [
            ResultsFriseCase(
              cibleKey: 'P1',
              code: 'P1',
              libelle: 'Période 1',
              statut: ResultsStatut.cloturee,
            ),
            ResultsFriseCase(
              cibleKey: 'P2',
              code: 'P2',
              libelle: 'Période 2',
              statut: ResultsStatut.enCours,
            ),
          ],
        ),
        ResultsFriseGroup(
          cibleKey: 'T2',
          cases: [
            ResultsFriseCase(
              cibleKey: 'P3',
              code: 'P3',
              libelle: 'Période 3',
              statut: ResultsStatut.aVenir,
            ),
          ],
        ),
      ],
    );

    final open = documentMixedFrises(const [closed]).single;

    expect(open.groupes.map((g) => g.selectionnable), [true, false]);
    expect(open.cases.map((c) => c.selectionnable), [true, true, false]);
  });

  test('un autre échec ne se redemande pas', () async {
    when(
      () => repository.proclamation('y', ResultsQuestion.opening),
    ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
    final cubit = DocumentsFriseCubit(repository);
    addTearDown(cubit.close);

    await cubit.load('y');

    expect(cubit.state.failure, isA<NetworkFailure>());
    verify(
      () => repository.proclamation('y', ResultsQuestion.opening),
    ).called(1);
    verifyNoMoreInteractions(repository);
  });
}
