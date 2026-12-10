import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/fiche/fee_control_promise_section.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La promesse dans l'aperçu d'un élève (Recouvrement v3, § 2.2).
void main() {
  final promise = PaymentPromise(
    id: 'p',
    studentId: 's',
    academicYearId: 'y',
    promisedFor: DateTime(2026, 12, 15),
    amount: Money.parse(5000, 'USD'),
    note: 'Le père passe vendredi',
    recordedAt: DateTime.utc(2026, 12, 9),
  );

  Future<({int edits, int cancels})> pump(
    WidgetTester tester, {
    PaymentPromise? value,
    PaymentPromiseState? state,
    bool suspends = false,
    double width = 360,
  }) async {
    var edits = 0;
    var cancels = 0;
    tester.view.physicalSize = Size(width, 800);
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
            size: Size(width, 800),
            textScaler: const TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: FeeControlPromiseSection(
                promise: value,
                state: state,
                suspendsMark: suspends,
                onEdit: () => edits++,
                onCancel: () => cancels++,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return (edits: edits, cancels: cancels);
  }

  testWidgets('sans promesse : une invitation à en poser une', (tester) async {
    await pump(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Aucune promesse en cours.'), findsOneWidget);
    expect(find.text('Enregistrer une promesse'), findsOneWidget);
    expect(find.text('Annuler la promesse'), findsNothing);
  });

  for (final width in [360.0, 1280.0]) {
    testWidgets('à $width dp, texte ×1,3 : date, effet, montant, note', (
      tester,
    ) async {
      await pump(
        tester,
        value: promise,
        state: PaymentPromiseState.inForce,
        suspends: true,
        width: width,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Promis pour le 15/12/2026'), findsOneWidget);
      expect(find.text('En vigueur'), findsOneWidget);
      expect(
        find.text(
          'Montant promis : ${MoneyFormat.format(Money.parse(5000, 'USD'))}',
        ),
        findsOneWidget,
      );
      expect(find.text('Le père passe vendredi'), findsOneWidget);
      expect(find.text('Renvoi suspendu : promesse en cours'), findsOneWidget);
    });
  }

  testWidgets('non tenue : elle le dit ; modifier et annuler remontent', (
    tester,
  ) async {
    var edits = 0;
    var cancels = 0;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: FeeControlPromiseSection(
            promise: promise,
            state: PaymentPromiseState.broken,
            suspendsMark: false,
            onEdit: () => edits++,
            onCancel: () => cancels++,
          ),
        ),
      ),
    );
    expect(find.text('Promesse non tenue'), findsOneWidget);
    await tester.tap(find.text('Modifier la promesse'));
    await tester.tap(find.text('Annuler la promesse'));
    expect((edits, cancels), (1, 1));
  });
}
