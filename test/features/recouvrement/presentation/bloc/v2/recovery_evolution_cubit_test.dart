import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_question.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_dashboard_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_dashboard_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_evolution_cubit.dart';

class _Repo extends Mock implements RecoveryDashboardRepository {}

void main() {
  const question = RecoveryQuestion(feeCodes: ['TUITION']);
  final evolution = RecoveryEvolution(
    asOf: DateTime(2026, 12, 9),
    granularity: RecoveryEvolutionGranularity.week,
    points: const [],
  );

  setUpAll(() => registerFallbackValue(question));

  test('une seule lecture pour les mêmes frais et périmètre', () async {
    final repo = _Repo();
    when(
      () => repo.evolution(any(), any()),
    ).thenAnswer((_) async => Right(evolution));
    final cubit = RecoveryEvolutionCubit(repo);

    await cubit.load('y', question);
    // Une autre règle ne change pas la courbe.
    await cubit.load(
      'y',
      question.copyWith(rule: RecoveryRuleKind.fullySettled),
    );

    expect(cubit.state.status, RecoveryLoadStatus.success);
    expect(cubit.state.evolution, evolution);
    verify(() => repo.evolution('y', any())).called(1);

    await cubit.load('y', const RecoveryQuestion(feeCodes: ['EXAM']));
    verify(() => repo.evolution('y', any())).called(1);
    await cubit.close();
  });

  test('un échec se relit au « Réessayer »', () async {
    final repo = _Repo();
    when(
      () => repo.evolution(any(), any()),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = RecoveryEvolutionCubit(repo);

    await cubit.load('y', question);
    expect(cubit.state.status, RecoveryLoadStatus.failure);

    await cubit.retry('y', question);
    verify(() => repo.evolution('y', any())).called(2);
    await cubit.close();
  });
}
