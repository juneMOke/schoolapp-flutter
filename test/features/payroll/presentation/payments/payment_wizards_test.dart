import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';

import '../../../../helpers/capture_bench.dart';
import '../../../../test_helpers/reference_formats.dart';
import '../../domain/payments/payment_builders.dart';
import 'payments_harness.dart';

const _settings = PayrollPaymentSettings(
  declarationEnabled: true,
  approvalMethods: [
    PayrollChoice(code: 'WHATSAPP', label: 'Par WhatsApp'),
    PayrollChoice(code: 'PHONE', label: 'Par téléphone'),
  ],
);

PaymentsBench _bench(
  PayrollAssistant kind, {
  String? staff,
  Map<String, int> cash = const {'USD': 500000},
  PayrollPaymentBook book = PayrollPaymentBook.empty,
}) => PaymentsBench(
  cash: cash,
  book: book,
  snapshot: demoSnapshot(settings: _settings),
)..cubit.openAssistant(PayrollAssistantRequest(kind, staffMemberId: staff));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await PaymentsBench.settle(tester);
}

/// Le bouton du pied : le dernier texte de ce nom à l'écran.
Future<void> _next(WidgetTester tester, String label) =>
    _tap(tester, find.widgetWithText(FilledButton, label));

void main() {
  setUpAll(PaymentsBench.registerFallbacks);

  group('formats', () {
    testAtReferenceFormats('paiement de salaires, quatre étapes', (
      tester,
      format,
    ) async {
      await _bench(
        PayrollAssistant.salaries,
      ).pump(tester, size: format.size, textScale: format.textScale);
      expect(find.text('Nouveau paiement de salaires'), findsOneWidget);
      await _tap(tester, find.text('Une sélection'));
      expect(tester.takeException(), isNull, reason: 'sélection');
      for (final step in ['Calcul', 'Montants à verser', 'Espèces & envoi']) {
        await _next(tester, step);
        expect(tester.takeException(), isNull, reason: step);
      }
      await _tap(tester, find.text("Déclarer avec l'accord du promoteur"));
      await _tap(tester, find.text('Oui, déjà payés'));
      expect(find.text('Tous ont signé'), findsOneWidget);
    });

    testAtReferenceFormats('payer des arriérés, deux étapes', (
      tester,
      format,
    ) async {
      await _bench(
        PayrollAssistant.arrears,
      ).pump(tester, size: format.size, textScale: format.textScale);
      expect(find.text("Nouveau paiement d'arriérés"), findsOneWidget);
      await _next(tester, 'Espèces & envoi');
      expect(find.text('Soumettre à la direction'), findsOneWidget);
    });

    testAtReferenceFormats('créer un arriéré, trois étapes', (
      tester,
      format,
    ) async {
      await _bench(
        PayrollAssistant.manualArrear,
      ).pump(tester, size: format.size, textScale: format.textScale);
      await _tap(tester, find.byType(Checkbox).at(1));
      await _next(tester, 'Nature & montant');
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is EteeloTextInput && w.label.startsWith('Montant par'),
        ),
        '50',
      );
      await tester.pump();
      await _next(tester, 'Approbation');
      expect(find.text("Soumettre l'arriéré"), findsOneWidget);
    });
  });

  group('salaires', () {
    testWidgets('soumettre garde le brouillon puis pose SUBMIT', (
      tester,
    ) async {
      final bench = _bench(PayrollAssistant.salaries);
      when(() => bench.payments.saveDraft(any())).thenAnswer((_) async {
        bench.book = PayrollPaymentBook(
          payments: [
            paymentOf(
              'p-9',
              status: PayrollPaymentStatus.draft,
              amounts: {
                for (final line in demoAmounts().entries)
                  line.key: (line.value.$1, line.value.$1, 0),
              },
            ),
          ],
        );
        return const Right('p-9');
      });
      await bench.pump(tester);
      for (final step in ['Calcul', 'Montants à verser', 'Espèces & envoi']) {
        await _next(tester, step);
      }
      await _next(tester, 'Soumettre à la direction');
      final draft =
          verify(() => bench.payments.saveDraft(captureAny())).captured.single
              as PayrollPaymentDraft;
      expect(draft.month, aug);
      expect(draft.lines, hasLength(5));
      final sent =
          verify(
                () => bench.payments.recordGesture('p-9', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.kind, PayrollPaymentGestureKind.submit);
      expect(bench.cubit.state.assistant, isNull);
      expect(bench.cubit.state.openId, 'p-9');
    });

    testWidgets('fermer en cours de saisie se confirme, sans rien écrire', (
      tester,
    ) async {
      final bench = _bench(PayrollAssistant.salaries);
      await bench.pump(tester);
      await _tap(tester, find.text('Une sélection'));
      await _next(tester, 'Annuler');
      expect(find.text('Abandonner ce paiement ?'), findsOneWidget);
      await _next(tester, 'Abandonner');
      expect(find.text('Nouveau paiement de salaires'), findsNothing);
      expect(bench.cubit.state.assistant, isNull);
      verifyNever(() => bench.payments.saveDraft(any()));
    });

    testWidgets('un mois au pointage ouvert se voit et ne se choisit pas', (
      tester,
    ) async {
      final bench =
          PaymentsBench(
              snapshot: demoSnapshot(months: const {}, withContracts: true),
            )
            ..cubit.openAssistant(
              const PayrollAssistantRequest(PayrollAssistant.salaries),
            );
      await bench.pump(tester);
      expect(
        find.textContaining("Le pointage de ce mois n'est pas clos"),
        findsWidgets,
      );
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Calcul'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('déclarer demande comment l\'accord a été donné', (
      tester,
    ) async {
      final bench = _bench(PayrollAssistant.salaries);
      await bench.pump(tester);
      for (final step in ['Calcul', 'Montants à verser', 'Espèces & envoi']) {
        await _next(tester, step);
      }
      await _tap(tester, find.text("Déclarer avec l'accord du promoteur"));
      FilledButton declare() => tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Déclarer le paiement'),
      );
      expect(declare().onPressed, isNull);
      await _tap(tester, find.text('Par WhatsApp'));
      expect(declare().onPressed, isNotNull);
    });

    testWidgets('sans hr.pay.declare, seule la validation existe', (
      tester,
    ) async {
      final bench = _bench(PayrollAssistant.salaries);
      await bench.pump(
        tester,
        permissions: const [Perm.hrPayRead, Perm.hrPayWrite],
      );
      for (final step in ['Calcul', 'Montants à verser', 'Espèces & envoi']) {
        await _next(tester, step);
      }
      expect(find.text('Demander la validation'), findsOneWidget);
      expect(find.text("Déclarer avec l'accord du promoteur"), findsNothing);
    });

    testWidgets('le disponible insuffisant avertit et propose d\'ajuster', (
      tester,
    ) async {
      final bench = _bench(
        PayrollAssistant.salaries,
        cash: const {'USD': 90000},
      );
      await bench.pump(tester, permissions: [...econome, Perm.treasuryRead]);
      for (final step in ['Calcul', 'Montants à verser', 'Espèces & envoi']) {
        await _next(tester, step);
      }
      await _tap(tester, find.text('Ajuster au disponible'));
      expect(find.textContaining('Les fonds couvrent'), findsOneWidget);
    });
  });

  testWidgets('lire n\'ouvre aucun assistant', (tester) async {
    final bench = _bench(PayrollAssistant.salaries);
    await bench.pump(tester, permissions: lecture);
    expect(find.text('Nouveau paiement de salaires'), findsNothing);
    expect(bench.cubit.state.assistant, isNull);
  });

  testWidgets('rendus', (tester) async {
    if (captureFolder.isEmpty) return;
    for (final (name, size) in const [
      ('360', Size(360, 740)),
      ('800', Size(800, 1280)),
      ('1280', Size(1280, 1100)),
      ('1440', Size(1440, 900)),
    ]) {
      await _bench(
        PayrollAssistant.salaries,
      ).pump(tester, size: size, permissions: [...econome, Perm.treasuryRead]);
      await _tap(tester, find.text('Une sélection'));
      await CaptureBench.shoot(tester, 'w$name-1');
      for (final (index, step) in [
        'Calcul',
        'Montants à verser',
        'Espèces & envoi',
      ].indexed) {
        await _next(tester, step);
        await CaptureBench.shoot(tester, 'w$name-${index + 2}');
      }
      await tester.pumpWidget(const SizedBox());
      await _bench(PayrollAssistant.arrears).pump(tester, size: size);
      await CaptureBench.shoot(tester, 'w$name-arr');
      await tester.pumpWidget(const SizedBox());
      await _bench(
        PayrollAssistant.manualArrear,
        staff: 'm-1',
      ).pump(tester, size: size);
      await CaptureBench.shoot(tester, 'w$name-man');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
