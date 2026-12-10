import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_reader.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_settings_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/settings/recovery_settings_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/settings/recovery_settings_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockReader extends Mock implements RecoverySettingsReader {}

class _MockRepo extends Mock implements RecoverySettingsRepository {}

/// Réglages ▸ Frais ▸ Recouvrement (v3, § 1.5).
void main() {
  late _MockRepo repo;
  late RecoverySettingsCubit cubit;

  setUpAll(() => registerFallbackValue(RecoveryRuleKind.fullySettled));

  late _MockReader reader;

  setUp(() {
    reader = _MockReader();
    repo = _MockRepo();
    when(
      () => reader.defaultRecoveryRule(),
    ).thenAnswer((_) async => RecoveryRuleKind.fullySettled);
    when(
      () => repo.saveDefaultRule(any()),
    ).thenAnswer((_) async => const Right(RecoveryRuleKind.exigibleSettled));
  });

  tearDown(() => cubit.close());

  // Le cubit naît DANS le test : né dans `setUp`, il vivrait hors de la zone
  // FakeAsync et ses émissions n'atteindraient jamais le widget.
  Future<void> pump(WidgetTester tester, {double width = 1280}) async {
    cubit = RecoverySettingsCubit(reader: reader, repository: repo);
    unawaited(cubit.load());
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            textScaler: const TextScaler.linear(1.3),
            disableAnimations: true,
          ),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: BlocProvider.value(
                value: cubit,
                child: const RecoverySettingsCard(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  for (final width in [360.0, 1280.0]) {
    testWidgets('à $width dp, texte ×1,3 : la règle en vigueur se lit', (
      tester,
    ) async {
      await pump(tester, width: width);

      expect(tester.takeException(), isNull);
      expect(
        find.text('Règle présélectionnée : a tout soldé.'),
        findsOneWidget,
      );
    });
  }

  testWidgets("rien à enregistrer tant que la règle n'a pas changé", (
    tester,
  ) async {
    await pump(tester);

    final save = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Enregistrer'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(save.onPressed, isNull);

    cubit.select(RecoveryRuleKind.exigibleSettled);
    await tester.pump();
    // Une image de plus : le select émet après la première.
    await tester.pump(const Duration(milliseconds: 10));
    final enabled = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Enregistrer'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(enabled.onPressed, isNotNull);
    await tester.ensureVisible(find.text('Enregistrer'));
    await tester.tap(find.text('Enregistrer'));
    await tester.pump();

    verify(
      () => repo.saveDefaultRule(RecoveryRuleKind.exigibleSettled),
    ).called(1);
    expect(find.text('Règle du recouvrement enregistrée.'), findsOneWidget);
  });
}
