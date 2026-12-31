import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';

import 'payment_builders.dart';

PayrollPaymentLedger _ledger({
  List<PayrollPayment> payments = const [],
  List<PayrollDisbursement> paid = const [],
}) => PayrollPaymentLedger(
  snapshotOf(disbursements: paid),
  PayrollPaymentBook(payments: payments),
);

List<String> _ids(
  PayrollPaymentsOverview overview,
  PayrollPaymentsQuestion question,
) => [
  for (final e in overview.visible(
    question,
    labelOf: (e) => 'Salaires · Août 2026 · ${e.trancheRank}e tranche',
    nameOf: (id) => id == 'm-1' ? 'Ngoyi Marthe' : 'Bokele Josiane',
  ))
    e.id,
];

void main() {
  group('historique', () {
    test('deux jours de versement : deux tranches, sans numéro', () {
      final overview = PayrollPaymentsOverview.of(
        _ledger(
          paid: [
            paidOut('m-1', 6000),
            paidOut('m-1', 4000, at: '2026-09-05T10:00:00Z'),
          ],
        ),
      );
      expect(overview.entries.map((e) => (e.trancheRank, e.day)), [
        (2, '2026-09-05'),
        (1, '2026-08-28'),
      ]);
      expect(overview.entries.every((e) => e.isHistory), isTrue);
      // Le dû d'alors : le net, moins ce qui avait déjà été versé.
      expect(overview.entries.map((e) => e.dueInCents), [4000, 10000]);
      expect(overview.entries.last.leftoverInCents, 4000);
    });
  });

  group('tuiles', () {
    final overview = PayrollPaymentsOverview.of(
      _ledger(
        payments: [
          paymentOf('p-sub'),
          paymentOf(
            'p-ok',
            status: PayrollPaymentStatus.approved,
            amounts: const {'m-2': (5000, 5000, 2000)},
          ),
          paymentOf(
            'p-decl',
            status: PayrollPaymentStatus.approved,
            amounts: const {'m-1': (100, 100, 0)},
            review: PayrollReviewStatus.toReview,
          ),
        ],
        paid: [paidOut('m-2', 2000, paymentId: 'p-ok')],
      ),
    );

    test('à valider, à vérifier, à verser, versé', () {
      expect(overview.toApprove, const PayrollPaymentsTally(1, {'USD': 10000}));
      expect(overview.toReview, const PayrollPaymentsTally(1, {'USD': 100}));
      expect(overview.toPay, const PayrollPaymentsTally(2, {'USD': 3100}));
      expect(overview.paid(null), const PayrollPaymentsTally(1, {'USD': 2000}));
    });

    test('filtres et recherche : tranche et mois en lettres compris', () {
      expect(
        _ids(
          overview,
          const PayrollPaymentsQuestion(status: PayrollPaymentsStatus.toPay),
        ),
        unorderedEquals(['p-ok', 'p-decl']),
      );
      expect(
        _ids(
          overview,
          const PayrollPaymentsQuestion(
            circuit: PayrollCircuitKind.declaration,
            review: PayrollReviewStatus.toReview,
          ),
        ),
        ['p-decl'],
      );
      expect(
        _ids(overview, const PayrollPaymentsQuestion(search: 'aout bokele')),
        ['p-ok'],
      );
      expect(
        _ids(overview, const PayrollPaymentsQuestion(month: '2026-05')),
        isEmpty,
      );
    });

    test('quitter la déclaration efface le filtre de vérification', () {
      const question = PayrollPaymentsQuestion(
        circuit: PayrollCircuitKind.declaration,
        review: PayrollReviewStatus.flagged,
      );
      expect(question.copyWith(circuit: () => null).review, isNull);
    });
  });

  test('tout versé sur la tablette : « Versé » sans attendre le serveur', () {
    final payment = paymentOf(
      'p',
      status: PayrollPaymentStatus.approved,
      amounts: const {'m-2': (5000, 5000, 5000)},
    );
    final entry = PayrollPaymentEntry.of(
      payment,
      _ledger(
        payments: [payment],
        paid: [paidOut('m-2', 5000, paymentId: 'p')],
      ),
    );
    expect(entry.status, PayrollPaymentStatus.paid);
    expect(entry.paidStaffCount, 1);
  });

  test('reçu par agent : salaires et arriérés à part, le plus reçu devant', () {
    final arrears = paymentOf(
      'p-arr',
      kind: PayrollPaymentKind.arrears,
      status: PayrollPaymentStatus.paid,
      amounts: const {'m-1': (1000, 1000, 1000)},
    );
    final overview = PayrollPaymentsOverview.of(
      _ledger(
        payments: [arrears],
        paid: [
          paidOut('m-1', 3000),
          paidOut('m-2', 5000),
          paidOut('m-1', 1000, paymentId: 'p-arr', at: '2026-09-04T10:00:00Z'),
        ],
      ),
    );
    final rows = overview.received(null, nameOf: (id) => id);
    expect(
      rows.map((r) => (r.staffMemberId, r.salariesInCents, r.arrearsInCents)),
      [('m-2', 5000, 0), ('m-1', 3000, 1000)],
    );
    expect(rows.last.payments, hasLength(2));
  });

  test('un paiement soumis ou approuvé retient la réouverture du mois', () {
    PayrollBlocker? blocker(PayrollPaymentStatus status) =>
        PayrollLedger.monthView(
          snapshotOf(),
          aug,
          book: PayrollPaymentBook(payments: [paymentOf('p', status: status)]),
        ).reopenBlocker;
    expect(
      blocker(PayrollPaymentStatus.submitted),
      PayrollBlocker.hasActivePayment,
    );
    expect(
      blocker(PayrollPaymentStatus.approved),
      PayrollBlocker.hasActivePayment,
    );
    expect(blocker(PayrollPaymentStatus.closed), isNull);
    expect(blocker(PayrollPaymentStatus.rejected), isNull);
  });

  test('caisse : le solde moins les espèces des paiements approuvés', () {
    final ledger = _ledger(
      payments: [
        paymentOf('p-1', status: PayrollPaymentStatus.approved),
        paymentOf(
          'p-2',
          status: PayrollPaymentStatus.approved,
          amounts: const {'m-2': (5000, 5000, 0)},
          modes: const {'m-2': PayoutMode.bank},
        ),
      ],
    );
    final forecast = PayrollCashForecast.of(
      ledger,
      currency: 'USD',
      needs: const {PayoutMode.cash: 4000, PayoutMode.bank: 900},
      balanceInCents: 12000,
    );
    expect(forecast.committedInCents, 10000);
    expect(forecast.availableInCents, 2000);
    expect(forecast.isShort, isTrue);
    expect(
      PayrollCashForecast.of(
        ledger,
        currency: 'USD',
        needs: const {PayoutMode.cash: 4000},
        balanceInCents: null,
      ).isShort,
      isFalse,
    );
  });
}
