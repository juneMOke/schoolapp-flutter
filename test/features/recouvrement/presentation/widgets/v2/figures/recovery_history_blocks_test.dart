import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_dashboard_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_evolution_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/figures/recovery_evolution_panel.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/figures/recovery_prior_arrears_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Recouvrement v3, lot 4 : la carte des arriérés et la courbe du taux.
void main() {
  Future<void> pump(WidgetTester tester, Widget child, {double width = 360}) {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: Size(width, 900),
            textScaler: const TextScaler.linear(1.3),
          ),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  RecoveryEvolutionPoint point(String day, int due, int paid, int? rate) =>
      RecoveryEvolutionPoint(
        periodEnd: DateTime.parse(day),
        currencies: [
          RecoveryEvolutionAmount(
            currency: 'USD',
            dueInCents: due,
            paidInCents: paid,
            ratePercent: rate,
          ),
        ],
      );

  group('arriérés', () {
    testWidgets('rien sans reste dû', (tester) async {
      await pump(
        tester,
        const RecoveryPriorArrearsCard(
          arrears: [
            RecoveryPriorArrear(
              currency: 'USD',
              outstandingInCents: 0,
              students: 0,
            ),
          ],
        ),
      );
      expect(find.text('Arriérés des années précédentes'), findsNothing);
    });

    for (final width in [360.0, 1280.0]) {
      testWidgets('à $width dp : le montant et les élèves', (tester) async {
        await pump(
          tester,
          const RecoveryPriorArrearsCard(
            arrears: [
              RecoveryPriorArrear(
                currency: 'USD',
                outstandingInCents: 125000,
                students: 4,
              ),
            ],
          ),
          width: width,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Arriérés des années précédentes'), findsOneWidget);
        expect(
          find.textContaining(MoneyFormat.format(Money.parse(125000, 'USD'))),
          findsOneWidget,
        );
        expect(find.textContaining('4 élèves'), findsOneWidget);
      });
    }
  });

  group('courbe', () {
    testWidgets('rien d\'émis : une phrase, pas de courbe', (tester) async {
      await pump(
        tester,
        RecoveryEvolutionPanel(
          state: RecoveryEvolutionState(
            status: RecoveryLoadStatus.success,
            evolution: RecoveryEvolution(
              asOf: DateTime(2026, 12, 9),
              granularity: RecoveryEvolutionGranularity.week,
              points: [point('2026-09-07', 0, 0, null)],
            ),
          ),
          onRetry: () {},
        ),
      );
      expect(
        find.text("Rien d'émis sur ces frais depuis le début de l'année."),
        findsOneWidget,
      );
    });

    for (final width in [360.0, 1280.0]) {
      testWidgets('à $width dp : le dernier taux et sa courbe', (tester) async {
        await pump(
          tester,
          RecoveryEvolutionPanel(
            state: RecoveryEvolutionState(
              status: RecoveryLoadStatus.success,
              evolution: RecoveryEvolution(
                asOf: DateTime(2026, 12, 9),
                granularity: RecoveryEvolutionGranularity.month,
                points: [
                  point('2026-09-30', 0, 0, null),
                  point('2026-10-31', 10000, 2500, 25),
                  point('2026-11-30', 10000, 6000, 60),
                ],
              ),
            ),
            onRetry: () {},
          ),
          width: width,
        );
        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
        expect(
          find.text('mois par mois, depuis le début de l\'année'),
          findsOneWidget,
        );
        expect(find.textContaining('USD · 60 % recouvrés'), findsOneWidget);
      });
    }

    testWidgets('un échec réseau propose de réessayer', (tester) async {
      var retried = 0;
      await pump(
        tester,
        RecoveryEvolutionPanel(
          state: const RecoveryEvolutionState(
            status: RecoveryLoadStatus.failure,
            failure: NetworkFailure(),
          ),
          onRetry: () => retried++,
        ),
        width: 1280,
      );
      await tester.tap(find.text('Réessayer'));
      expect(retried, 1);
    });
  });
}
