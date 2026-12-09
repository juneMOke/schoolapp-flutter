import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/settings/recovery_settings_cubit.dart';

class _MockReader extends Mock implements RecoverySettingsReader {}

class _MockRepo extends Mock implements RecoverySettingsRepository {}

void main() {
  late _MockReader reader;
  late _MockRepo repo;

  setUpAll(() => registerFallbackValue(RecoveryRuleKind.fullySettled));

  setUp(() {
    reader = _MockReader();
    repo = _MockRepo();
    when(
      () => reader.defaultRecoveryRule(),
    ).thenAnswer((_) async => RecoveryRuleKind.fullySettled);
  });

  RecoverySettingsCubit cubit() =>
      RecoverySettingsCubit(reader: reader, repository: repo);

  test(
    'charge la règle rangée ; rien à enregistrer tant que rien ne change',
    () async {
      final c = cubit();
      await c.load();

      expect(c.state.current, RecoveryRuleKind.fullySettled);
      expect(c.state.dirty, isFalse);
    },
  );

  test('seules les deux règles du contrat se choisissent', () async {
    final c = cubit();
    await c.load();

    c.select(RecoveryRuleKind.somePayment);
    expect(c.state.selected, RecoveryRuleKind.fullySettled);

    c.select(RecoveryRuleKind.exigibleSettled);
    expect(c.state.dirty, isTrue);
  });

  test('enregistrée : la règle acceptée devient la règle en vigueur', () async {
    when(
      () => repo.saveDefaultRule(any()),
    ).thenAnswer((_) async => const Right(RecoveryRuleKind.exigibleSettled));
    final c = cubit();
    await c.load();
    c.select(RecoveryRuleKind.exigibleSettled);

    await c.save();

    expect(c.state.status, RecoverySettingsStatus.saved);
    expect(c.state.current, RecoveryRuleKind.exigibleSettled);
    expect(c.state.dirty, isFalse);
  });

  test("refusée : l'ancienne règle reste, le choix aussi", () async {
    when(
      () => repo.saveDefaultRule(any()),
    ).thenAnswer((_) async => const Left(NetworkFailure('hors ligne')));
    final c = cubit();
    await c.load();
    c.select(RecoveryRuleKind.exigibleSettled);

    await c.save();

    expect(c.state.status, RecoverySettingsStatus.failed);
    expect(c.state.failure, isA<NetworkFailure>());
    expect(c.state.current, RecoveryRuleKind.fullySettled);
    expect(c.state.selected, RecoveryRuleKind.exigibleSettled);
  });
}
