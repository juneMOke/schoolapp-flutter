import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway_panel.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../domain/payments/payment_builders.dart';
import 'payments_harness.dart';

PayrollPayment _payment(
  String id,
  PayrollPaymentStatus status, {
  PayrollReviewStatus? review,
}) => paymentOf(
  id,
  reference: 'PAI-$id',
  status: status,
  review: review,
  amounts: demoAmounts(paid: status == PayrollPaymentStatus.paid),
);

PaymentsBench _bench() => PaymentsBench(
  snapshot: demoSnapshot(paid: allPaid('3')),
  payments: [
    _payment('1', PayrollPaymentStatus.submitted),
    _payment('2', PayrollPaymentStatus.approved),
    _payment(
      '3',
      PayrollPaymentStatus.paid,
      review: PayrollReviewStatus.toReview,
    ),
    _payment('4', PayrollPaymentStatus.draft),
  ],
);

Widget _panel(PaymentsGate gate) =>
    SingleChildScrollView(child: PaymentsGatewayPanel(gate: gate));

void main() {
  setUpAll(PaymentsBench.registerFallbacks);

  for (final gate in PaymentsGate.values) {
    testAtReferenceFormats('${gate.name} tient', (tester, format) async {
      final bench = _bench();
      await bench.cubit.load();
      await bench.pump(
        tester,
        permissions: direction,
        size: format.size,
        textScale: format.textScale,
        child: _panel(gate),
      );
      final wanted = switch (gate) {
        PaymentsGate.approve => 'PAI-1',
        PaymentsGate.pay => 'PAI-2',
        PaymentsGate.review => 'PAI-3',
      };
      for (final id in ['1', '2', '3', '4']) {
        expect(
          find.textContaining('PAI-$id'),
          'PAI-$id' == wanted ? findsOneWidget : findsNothing,
        );
      }
    });
  }

  testWidgets('la direction valide depuis les Dépenses', (tester) async {
    final bench = _bench();
    await bench.cubit.load();
    await bench.pump(
      tester,
      permissions: direction,
      child: _panel(PaymentsGate.approve),
    );
    await tester.tap(find.text('Valider'));
    await PaymentsBench.settle(tester);
    final sent =
        verify(
              () => bench.payments.recordGesture('1', captureAny()),
            ).captured.single
            as PayrollGestureInput;
    expect(sent.kind, PayrollPaymentGestureKind.approve);
  });

  testWidgets('l\'économe attend la direction', (tester) async {
    final bench = _bench();
    await bench.cubit.load();
    await bench.pump(tester, child: _panel(PaymentsGate.approve));
    expect(find.text('Valider'), findsNothing);
    expect(find.text('Attend la direction'), findsOneWidget);
  });

  testWidgets('rien à montrer : le panneau n\'existe pas', (tester) async {
    final bench = PaymentsBench();
    await bench.cubit.load();
    await bench.pump(tester, child: _panel(PaymentsGate.pay));
    expect(find.byType(Text), findsNothing);
  });

  group('Dépenses salariales', () {
    final today = DateTime(2026, 9, 5);

    test('un mois passé par un paiement ne se verse plus de sa carte', () {
      final view = SalariesView.of(
        demoSnapshot(),
        today,
        book: PayrollPaymentBook(
          payments: [_payment('2', PayrollPaymentStatus.approved)],
        ),
      );
      expect(view.payments.single.id, '2');
      expect(view.cards.where((o) => o.month == aug), isEmpty);
      expect(view.open, isEmpty);
      expect(view.order(aug), isNotNull);
      expect(view.paysDirectly(view.order(aug)!), isFalse);
      // Le décidé du paiement, pas le net du mois.
      expect(view.remaining, {'USD': 179300});
      expect(view.oldestOpenMonth, aug);
    });

    test('un mois d\'avant la v2, sans paiement, se verse comme avant', () {
      final view = SalariesView.of(demoSnapshot(), today);
      expect(view.paysDirectly(view.order(aug)!), isTrue);
      expect(view.remaining, {'USD': 179470});
    });

    test('un brouillon ne réserve rien et ne remplace rien', () {
      final view = SalariesView.of(
        demoSnapshot(),
        today,
        book: PayrollPaymentBook(
          payments: [_payment('4', PayrollPaymentStatus.draft)],
        ),
      );
      expect(view.payments, isEmpty);
      expect(view.paysDirectly(view.order(aug)!), isTrue);
    });
  });
}
