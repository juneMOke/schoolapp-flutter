import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';

import '../../../../helpers/capture_bench.dart';
import '../../../../test_helpers/reference_formats.dart';
import '../../domain/payments/payment_builders.dart';
import 'payments_harness.dart';

PayrollPayment _gestured(
  PayrollPaymentStatus status, {
  PayrollReviewStatus? review,
  bool paid = false,
}) => paymentOf(
  'p-1',
  status: status,
  reference: 'PAI-202609-01',
  amounts: demoAmounts(paid: paid),
  modes: const {
    'm-2': PayoutMode.bank,
    'm-4': PayoutMode.mobileMoney,
    'm-5': PayoutMode.mobileMoney,
  },
  review: review,
  gestures: [
    PayrollPaymentGesture(
      id: 'g-0',
      kind: review == null
          ? PayrollPaymentGestureKind.submit
          : PayrollPaymentGestureKind.declare,
      at: '2026-09-05T09:00:00Z',
      authorName: 'Marthe NGOYI',
    ),
  ],
  declaration: review == null
      ? null
      : const PayrollPaymentDeclaration(
          approvalMethodCode: 'WHATSAPP',
          approvalMethodLabel: 'Par WhatsApp',
          alreadyPaid: true,
        ),
);

/// Une école en route : un paiement à valider, une déclaration versée à
/// vérifier, et deux versements d'avant la v2.
PaymentsBench _school({bool online = true}) => PaymentsBench(
  online: online,
  cash: const {'USD': 500000},
  snapshot: demoSnapshot(
    paid: [
      ('m-1', 20000, 'p-2', '2026-09-04T10:00:00Z'),
      ('m-2', 10000, null, '2026-08-28T10:00:00Z'),
      ('m-3', 12000, null, '2026-08-28T10:00:00Z'),
    ],
  ),
  payments: [
    _gestured(PayrollPaymentStatus.submitted),
    paymentOf(
      'p-2',
      reference: 'PAI-202609-02',
      status: PayrollPaymentStatus.paid,
      review: PayrollReviewStatus.toReview,
      amounts: const {'m-1': (20000, 20000, 20000)},
      at: '2026-09-04T09:00:00Z',
    ),
  ],
);

PaymentsBench _one(
  PayrollPaymentStatus status, {
  PayrollReviewStatus? review,
  bool paid = false,
  bool online = true,
}) => PaymentsBench(
  online: online,
  cash: const {'USD': 500000},
  snapshot: demoSnapshot(paid: paid ? allPaid('p-1') : const []),
  payments: [_gestured(status, review: review, paid: paid)],
)..cubit.openPayment('p-1');

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await PaymentsBench.settle(tester);
}

void main() {
  setUpAll(PaymentsBench.registerFallbacks);

  group('formats', () {
    testAtReferenceFormats('la liste tient', (tester, format) async {
      await _school().pump(
        tester,
        size: format.size,
        textScale: format.textScale,
      );
      expect(find.textContaining('PAI-202609-01'), findsWidgets);
    });

    testAtReferenceFormats('reçu par agent tient', (tester, format) async {
      final bench = _school();
      bench.cubit.ask(
        bench.cubit.state.question.copyWith(view: PayrollPaymentsView.agents),
      );
      await bench.pump(tester, size: format.size, textScale: format.textScale);
      expect(find.textContaining('NGOYI KABEYA'), findsWidgets);
    });

    testAtReferenceFormats('un paiement à verser tient', (
      tester,
      format,
    ) async {
      await _one(
        PayrollPaymentStatus.approved,
      ).pump(tester, size: format.size, textScale: format.textScale);
      expect(find.text('Enregistrer les versements'), findsOneWidget);
    });

    testAtReferenceFormats('une déclaration à vérifier tient', (
      tester,
      format,
    ) async {
      await _one(
        PayrollPaymentStatus.paid,
        review: PayrollReviewStatus.toReview,
        paid: true,
      ).pump(
        tester,
        permissions: direction,
        size: format.size,
        textScale: format.textScale,
      );
      expect(find.text('Conforme'), findsOneWidget);
    });

    testAtReferenceFormats('la fenêtre des versements tient', (
      tester,
      format,
    ) async {
      await _one(
        PayrollPaymentStatus.approved,
      ).pump(tester, size: format.size, textScale: format.textScale);
      await _tap(tester, find.text('Enregistrer les versements'));
      expect(find.text('Tous ont signé'), findsOneWidget);
    });

    testAtReferenceFormats('la fenêtre d\'un agent tient', (
      tester,
      format,
    ) async {
      await _one(
        PayrollPaymentStatus.paid,
        paid: true,
      ).pump(tester, size: format.size, textScale: format.textScale);
      await _tap(tester, find.textContaining('NGOYI KABEYA').first);
      expect(find.text('Ouvrir le dossier'), findsOneWidget);
      for (final tab in ['Calcul', 'Bulletin', 'Suivi']) {
        await _tap(tester, find.textContaining(tab).last);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });
  });

  group('droits', () {
    testWidgets('lire ne montre aucun geste', (tester) async {
      await _one(
        PayrollPaymentStatus.submitted,
      ).pump(tester, permissions: lecture);
      expect(find.text('Valider'), findsNothing);
      expect(find.text('Retirer'), findsNothing);
      expect(find.text('Attend la direction'), findsOneWidget);
    });

    testWidgets('lire ne propose aucun assistant', (tester) async {
      await _school().pump(tester, permissions: lecture);
      expect(find.text('Paiement de salaires'), findsNothing);
    });

    testWidgets('l\'économe retire, la direction tranche', (tester) async {
      await _one(PayrollPaymentStatus.submitted).pump(tester);
      expect(find.text('Retirer'), findsOneWidget);
      expect(find.text('Valider'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await _one(
        PayrollPaymentStatus.submitted,
      ).pump(tester, permissions: direction);
      expect(find.text('Refuser'), findsOneWidget);
      expect(find.text('Valider'), findsOneWidget);
    });
  });

  group('gestes', () {
    testWidgets('valider pose APPROVE et le dit', (tester) async {
      final bench = _one(PayrollPaymentStatus.submitted);
      await bench.pump(tester, permissions: direction);
      await _tap(tester, find.text('Valider'));
      final sent =
          verify(
                () => bench.payments.recordGesture('p-1', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.kind, PayrollPaymentGestureKind.approve);
      expect(find.textContaining('Paiement validé'), findsOneWidget);
    });

    testWidgets('hors ligne, valider se grise', (tester) async {
      final bench = _one(PayrollPaymentStatus.submitted, online: false);
      await bench.pump(tester, permissions: direction);
      await _tap(tester, find.text('Valider'));
      verifyNever(() => bench.payments.recordGesture(any(), any()));
      expect(find.textContaining('Hors ligne :'), findsOneWidget);
    });

    testWidgets('refuser exige un motif de 4 caractères', (tester) async {
      final bench = _one(PayrollPaymentStatus.submitted);
      await bench.pump(tester, permissions: direction);
      await _tap(tester, find.text('Refuser'));
      await tester.enterText(find.byType(EditableText).last, 'non');
      await tester.pump();
      await _tap(tester, find.text('Refuser').last);
      verifyNever(() => bench.payments.recordGesture(any(), any()));
      await tester.enterText(
        find.byType(EditableText).last,
        'Montants à revoir',
      );
      await tester.pump();
      await _tap(tester, find.text('Refuser').last);
      final sent =
          verify(
                () => bench.payments.recordGesture('p-1', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.reason, 'Montants à revoir');
    });

    testWidgets('verser : une signature par agent, à son rythme', (
      tester,
    ) async {
      final bench = _one(PayrollPaymentStatus.approved);
      await bench.pump(tester, size: const Size(1280, 1200));
      await _tap(tester, find.text('Enregistrer les versements'));
      expect(find.text('Cochez les agents payés'), findsOneWidget);
      await _tap(tester, find.byType(Checkbox).first);
      await _tap(tester, find.textContaining('Verser à 1 agent'));
      final sent =
          verify(() => bench.payments.disburse(captureAny())).captured.single
              as PayrollPaymentPayoutDraft;
      expect(sent.staffMemberId, 'm-1');
      expect(sent.payout.signedRegister, isTrue);
      expect(sent.payout.batchId, isNull);
      expect(sent.amounts, [49500]);
      await tester.pump(const Duration(seconds: 3));
    });
  });

  group('états', () {
    testWidgets('chargement manqué', (tester) async {
      await PaymentsBench(failure: const NetworkFailure('x')).pump(tester);
      expect(find.text('Réessayer'), findsOneWidget);
    });

    testWidgets('aucun paiement', (tester) async {
      await PaymentsBench().pump(tester);
      expect(find.text('Aucun paiement'), findsOneWidget);
    });

    testWidgets('fichier du personnel vide', (tester) async {
      await PaymentsBench(snapshot: snapshotOf(nets: const {})).pump(tester);
      expect(find.text('Ouvrir le fichier du personnel'), findsOneWidget);
    });

    testWidgets('un paiement introuvable ramène à la liste', (tester) async {
      final bench = _school()..cubit.openPayment('perdu');
      await bench.pump(tester);
      expect(find.text('Paiement introuvable'), findsOneWidget);
      await _tap(tester, find.text('Retour aux paiements'));
      expect(find.text('Paiements'), findsWidgets);
    });
  });

  // Les rendus à comparer aux maquettes : rien sans `CAPTURES`.
  testWidgets('rendus', (tester) async {
    if (captureFolder.isEmpty) return;
    for (final (name, size) in const [
      ('360', Size(360, 2200)),
      ('800', Size(800, 1392)),
      ('1280', Size(1280, 1230)),
      ('1440', Size(1440, 1215)),
    ]) {
      await _school().pump(
        tester,
        size: size,
        permissions: [...econome, Perm.treasuryRead],
      );
      await CaptureBench.shoot(tester, 'f$name');
      await tester.pumpWidget(const SizedBox());
      await _one(
        PayrollPaymentStatus.approved,
      ).pump(tester, size: size, permissions: [...econome, Perm.treasuryRead]);
      await CaptureBench.shoot(tester, 'd$name-valide');
      await _tap(tester, find.text('Enregistrer les versements'));
      await CaptureBench.shoot(tester, 'd$name-verser');
      await tester.pumpWidget(const SizedBox());
      await _one(
        PayrollPaymentStatus.paid,
        review: PayrollReviewStatus.toReview,
        paid: true,
      ).pump(tester, size: size, permissions: direction);
      await CaptureBench.shoot(tester, 'd$name-decl');
      await _tap(tester, find.textContaining('NGOYI KABEYA').first);
      await CaptureBench.shoot(tester, 'd$name-agent');
      await tester.pumpWidget(const SizedBox());
    }
  });
}
