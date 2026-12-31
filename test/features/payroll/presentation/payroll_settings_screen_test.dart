import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_advances_page.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_simulation.dart';

import '../../../test_helpers/reference_formats.dart';
import '../payroll_config_samples.dart';
import 'payroll_screen_harness.dart';

/// RH · Paie ▸ Configuration v2 (le barème) et ▸ Avances & prêts.
void main() {
  late PayrollConfigHarness harness;

  setUp(() => harness = PayrollConfigHarness());

  final fields = find.byType(TextField);
  // Le premier champ de la page : le forfait IPR en dollars.
  final ipr = fields.first;

  Future<void> tall(
    WidgetTester tester, [
    Size size = const Size(1280, 5600),
  ]) => Future.sync(() => setTestWindow(tester, size));

  Future<void> type(WidgetTester tester, Finder field, String text) async {
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pumpAndSettle();
  }

  Future<void> review(WidgetTester tester) async {
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('Enregistrer le barème').last);
    await tester.pumpAndSettle();
  }

  PayrollSettings sent() =>
      verify(() => harness.online.save(captureAny())).captured.single
          as PayrollSettings;

  for (final (name, settings) in [
    ('une devise', payrollConfigSettings),
    ('deux devises', payrollConfigTwoCurrencies),
  ]) {
    testAtReferenceFormats('le barème, $name', (tester, format) async {
      await harness.pump(tester, settings: settings);
      expect(find.text('Configuration de la paie'), findsWidgets);
      for (final title in [
        'IPR — Impôt professionnel sur les rémunérations (DGI)',
        'Retenues internes & compléments',
        'Façons de donner l’accord',
        'Bulletin de paie',
        'Net à payer',
      ]) {
        await tester.ensureVisible(find.text(title));
        await tester.pumpAndSettle();
      }
      // Une saisie : la barre basse tient aussi.
      await type(tester, ipr, '5000');
      expect(
        find.text('Corrigez les champs en rouge pour enregistrer'),
        findsOneWidget,
      );
      await type(tester, ipr, '3');
      await review(tester);
      expect(find.text('1 réglage modifié'), findsOneWidget);
    });
  }

  testAtReferenceFormats('Avances & prêts', (tester, format) async {
    await pumpPayrollScreen(
      tester,
      snapshot: payrollConfigSnapshot(),
      child: const PayrollAdvancesScreen(),
    );

    expect(find.text('Aucune avance accordée'), findsOneWidget);
  });

  group('droits', () {
    testWidgets('l économe lit tout, sans rien pouvoir changer', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(
        tester,
        permissions: const [Perm.hrPayRead, Perm.hrPayWrite],
      );
      expect(find.text('Lecture seule · la direction modifie'), findsOneWidget);
      expect(find.text('Enregistrer le barème'), findsNothing);
      expect(find.text('Valeurs par défaut'), findsNothing);
      expect(find.text('Rétablir tout le barème par défaut'), findsNothing);
      expect(find.text('Ajouter un motif'), findsNothing);
      expect(find.textContaining('Basculez'), findsNothing);
      expect(tester.widget<TextField>(ipr).enabled, isFalse);
      for (final toggle in tester.widgetList<Switch>(find.byType(Switch))) {
        expect(toggle.onChanged, isNull);
      }
      // La simulation, elle, reste ouverte.
      final gross = find
          .descendant(
            of: find.byType(PayrollConfigSimulation),
            matching: fields,
          )
          .first;
      expect(tester.widget<TextField>(gross).enabled, isNot(isFalse));
    });

    testWidgets('un serveur plus ancien : ni Paiements ni charges', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester, settings: PayrollSettings.defaults);
      expect(find.text('INPP'), findsNothing);
      expect(find.text('Façons de donner l’accord'), findsNothing);
      expect(find.text('Bulletin de paie'), findsNothing);
      expect(find.text('Avances & prêts'), findsWidgets);
    });
  });

  group('modifier', () {
    testWidgets('signalé partout, puis « Annuler » remet tout', (tester) async {
      await tall(tester);
      await harness.pump(tester);
      expect(
        find.text('Barème à jour · modifié le 29 août 2026'),
        findsOneWidget,
      );
      await type(tester, ipr, '3');
      expect(find.text('1 modification non enregistrée'), findsOneWidget);
      expect(find.text('modifié'), findsOneWidget);
      expect(find.text('1 modif.'), findsOneWidget);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(find.text('modifié'), findsNothing);
      expect(tester.widget<TextField>(ipr).controller!.text, '2,00');
    });

    testWidgets('retaper la même valeur autrement n est pas une modification', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '2');
      expect(find.text('modifié'), findsNothing);
      expect(find.text('Enregistrer'), findsNothing);
    });

    testWidgets('hors bornes : refusé, et absent de la simulation', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '5000');
      expect(
        find.text('Montant forfaitaire entre 0,00 et 1\u00a0000,00'),
        findsOneWidget,
      );
      expect(
        find.text('Les valeurs en rouge ne sont pas appliquées.'),
        findsOneWidget,
      );
      await review(tester);
      expect(find.text('Revoir'), findsNothing);
      verifyNever(() => harness.online.save(any()));
    });

    testWidgets('« Valeurs par défaut » ne touche que sa rubrique', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester);
      // La deuxième carte : l'IPR.
      await tester.tap(find.text('Valeurs par défaut').at(1));
      await tester.pumpAndSettle();
      expect(find.text('1 modification non enregistrée'), findsOneWidget);
      expect(tester.widget<TextField>(ipr).controller!.text, '0,00');
      verifyNever(() => harness.online.save(any()));
    });

    testWidgets('un motif s ajoute ; un motif connu se retire en s archivant', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester);
      await tester.tap(find.text('Ajouter un motif'));
      await tester.pumpAndSettle();
      await tester.enterText(fields.last, 'Reçu illisible');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Retirer « Pas de liste d’émargement »'));
      await tester.pumpAndSettle();
      await review(tester);
      await confirm(tester);
      final reasons = sent().payments.flagReasons;
      expect(reasons.map((r) => (r.code, r.archived)), [
        ('NO_SHEET', true),
        ('AMOUNT', false),
        ('RECU_ILLISIBLE', false),
      ]);
    });
  });

  group('enregistrer', () {
    testWidgets('le récapitulatif montre l effet, puis part en ligne sur la '
        'version vue', (tester) async {
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '3');
      await review(tester);
      expect(
        find.textContaining('octobre 2026', findRichText: true),
        findsWidgets,
      );
      expect(find.text('IPR forfaitaire (\$)'), findsWidgets);
      await tester.tap(find.text('Revoir'));
      await tester.pumpAndSettle();
      verifyNever(() => harness.online.save(any()));

      await review(tester);
      await confirm(tester);
      final settings = sent();
      expect(settings.of('USD').iprFlatInCents, 300);
      expect(settings.version, 7);
      expect(find.text('Enregistrer'), findsNothing);
      expect(find.textContaining('Barème de paie enregistré'), findsOneWidget);
      // L'historique se relit.
      verify(harness.history.versions).called(2);
    });

    testWidgets('déclarer sans plafond se confirme à part', (tester) async {
      await tall(tester);
      await harness.pump(tester);
      await tester.tap(
        find.text('Autoriser la déclaration avec l’accord du promoteur'),
      );
      await tester.pumpAndSettle();
      await review(tester);
      await confirm(tester);
      verifyNever(() => harness.online.save(any()));
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await confirm(tester);
      expect(sent().payments.declarationEnabled, isTrue);
    });

    testWidgets('hors ligne : rien ne part, la saisie reste', (tester) async {
      harness.connected = false;
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '3');
      await review(tester);
      await confirm(tester);
      verifyNever(() => harness.online.save(any()));
      expect(find.textContaining('Pas de réseau'), findsOneWidget);
      expect(find.text('modifié'), findsOneWidget);
    });

    testWidgets('changé ailleurs : relu, jamais rejoué, saisie gardée', (
      tester,
    ) async {
      harness.refuse(
        PayrollPaymentRuleFailure(PayrollPaymentRule.settingsChanged),
      );
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '3');
      await review(tester);
      await confirm(tester);
      verify(() => harness.online.save(any())).called(1);
      expect(harness.rereads, 1);
      expect(find.textContaining('sur un autre poste'), findsOneWidget);
      expect(find.text('modifié'), findsOneWidget);
    });

    testWidgets('un refus se dit', (tester) async {
      harness.refuse(const UnauthorizedFailure());
      await tall(tester);
      await harness.pump(tester);
      await type(tester, ipr, '3');
      await review(tester);
      await confirm(tester);
      expect(
        find.text('Votre compte ne peut pas modifier le barème.'),
        findsOneWidget,
      );
    });
  });

  group('historique', () {
    testWidgets('l œil ouvre avant → après, un réglage inconnu compris', (
      tester,
    ) async {
      await tall(tester);
      await harness.pump(tester);
      expect(find.text('En vigueur'), findsOneWidget);
      await tester.ensureVisible(find.textContaining('MBUYI'));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('MBUYI'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Version 7', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Autre réglage'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('sans réseau, il s explique et le barème reste lisible', (
      tester,
    ) async {
      when(
        harness.history.versions,
      ).thenAnswer((_) async => const Left(NetworkFailure()));
      await tall(tester);
      await harness.pump(tester);
      expect(find.text('L’historique se lit avec le réseau.'), findsOneWidget);
      expect(find.text('Barème à jour'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('un refus ne propose pas de réessayer', (tester) async {
      when(
        harness.history.versions,
      ).thenAnswer((_) async => const Left(UnauthorizedFailure()));
      await tall(tester);
      await harness.pump(tester);
      expect(find.text('Réessayer'), findsNothing);
    });
  });

  testWidgets('une tuile mène à sa rubrique, que le menu allume', (
    tester,
  ) async {
    await tall(tester, const Size(1280, 800));
    await harness.pump(tester);
    await tester.tap(find.text('ARRIÉRÉS'));
    await tester.pumpAndSettle();
    final title = find.text('Ordre de règlement et arriérés créés à la main');
    expect(tester.getTopLeft(title).dy, inInclusiveRange(0, 200));
    expect(
      tester
          .getSemantics(find.text('Arriérés').first)
          .flagsCollection
          .isSelected
          .toString(),
      'Tristate.isTrue',
    );
  });
}
