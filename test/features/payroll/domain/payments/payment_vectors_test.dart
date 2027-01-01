import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_cancellation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_allocation.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_available.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_digest.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_history.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_progress.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_share.dart';

/// Les vecteurs partagés avec le serveur (`generate-payment-vectors.py`) :
/// chaque cas est rejoué, aucun n'est recopié ici.
void main() {
  List<Map<String, dynamic>> casesOf(String name) {
    final json =
        jsonDecode(File('test/fixtures/payroll/$name.json').readAsStringSync())
            as Map<String, dynamic>;
    final cases = (json['cases'] as List).cast<Map<String, dynamic>>();
    if (cases.isEmpty) throw StateError('Vecteurs vides : $name');
    return cases;
  }

  List<Map<String, dynamic>> rows(Object? raw) =>
      (raw! as List).cast<Map<String, dynamic>>();

  group('§3.1 somme disponible', () {
    for (final c in casesOf('payment-available-vectors')) {
      test(c['name'], () {
        final result = PayrollAvailable.of(
          netInCents: c['netInCents'] as int,
          liveInCents: [
            for (final d in rows(c['disbursements']))
              if (d['cancelled'] != true) d['amountInCents'] as int,
          ],
          payments: [
            for (final p in rows(c['payments']))
              (
                status: PayrollPaymentStatus.fromWire(p['status'] as String),
                amountInCents: p['amountInCents'] as int,
                paidInCents: p['paidInCents'] as int,
              ),
          ],
        );
        expect({
          'paidInCents': result.paidInCents,
          'reservedInCents': result.reservedInCents,
          'availableInCents': result.availableInCents,
        }, c['expected']);
      });
    }

    test('un état inconnu réserve : jamais deux fois le même argent', () {
      final result = PayrollAvailable.of(
        netInCents: 10000,
        liveInCents: const [],
        payments: [
          (
            status: PayrollPaymentStatus.fromWire('SUSPENDED'),
            amountInCents: 6000,
            paidInCents: 0,
          ),
        ],
      );
      expect(result.availableInCents, 4000);
    });
  });

  group('§3.2 part et arrondi', () {
    for (final c in casesOf('payment-share-vectors')) {
      test(c['name'], () {
        expect(
          PayrollPaymentShare.amountOf(
            availableInCents: c['availableInCents'] as int,
            sharePercent: c['sharePercent'] as int,
            roundingStepInCents: c['roundingStepInCents'] as int,
            fixedPayoutInCents: c['fixedPayoutInCents'] as int?,
            committedInCents: c['committedInCents'] as int,
          ),
          c['expectedInCents'],
        );
      });
    }
  });

  group('§3.3 répartition des arriérés', () {
    for (final c in casesOf('arrears-allocation-vectors')) {
      test(c['name'], () {
        final result = PayrollArrearsAllocation.split(
          amountInCents: c['amountInCents'] as int,
          order: PayrollArrearsOrder.fromWire(c['order'] as String),
          arrears: [
            for (final a in rows(c['arrears']))
              (
                id: a['id'] as String,
                source: PayrollItemSource.fromWire(a['source'] as String),
                month: a['month'] as String,
                dueInCents: a['dueInCents'] as int,
                prioritized: a['prioritized'] as bool,
              ),
          ],
        );
        expect([
          for (final r in result)
            {'id': r.id, 'amountInCents': r.amountInCents},
        ], c['expected']);
      });
    }
  });

  group('§3.4 payé, différé, non payé', () {
    for (final c in casesOf('payment-progress-vectors')) {
      test(c['name'], () {
        final result = PayrollProgress.of(
          netInCents: c['netInCents'] as int,
          paidInCents: c['paidInCents'] as int,
          frozenDeferredInCents: c['frozenDeferredInCents'] as int,
          monthHasPayment: c['monthHasPayment'] as bool,
          decisions: [
            for (final d in rows(c['decisions']))
              (
                submissionRank: d['submissionRank'] as int,
                status: PayrollPaymentStatus.fromWire(d['status'] as String),
                dueInCents: d['dueInCents'] as int,
                amountInCents: d['amountInCents'] as int,
              ),
          ],
        );
        expect({
          'paidInCents': result.paidInCents,
          'deferredInCents': result.deferredInCents,
          'unpaidInCents': result.unpaidInCents,
        }, c['expected']);
      });
    }
  });

  group('§3.5 historique', () {
    for (final c in casesOf('payment-history-vectors')) {
      test(c['name'], () {
        var id = 0;
        final result = PayrollPaymentHistory.of([
          for (final d in rows(c['disbursements']))
            PayrollDisbursement(
              id: 'd-${id++}',
              month: d['month'] as String,
              staffMemberId: d['staffMemberId'] as String,
              validationGestureId: 'g',
              amount: Money(d['amountInCents'] as int, d['currency'] as String),
              mode: PayoutMode.cash,
              paidAt: d['paidAt'] as String,
              batchId: d['batchId'] as String?,
              paymentId: d['paymentId'] as String?,
              cancellation: d['cancelled'] == true
                  ? const PayrollCancellation(
                      id: 'c',
                      reason: 'erreur',
                      cancelledAt: '2026-08-29T10:00:00Z',
                      syncState: RecordSyncState.synced,
                    )
                  : null,
            ),
        ]);
        expect([
          for (final g in result)
            {
              'key': g.key,
              'month': g.month,
              'currency': g.currency,
              'day': g.day,
              'amountInCents': g.amountInCents,
              'staffCount': g.staffCount,
            },
        ], c['expected']);
      });
    }
  });

  group('§3.6 empreinte', () {
    for (final c in casesOf('payment-digest-vectors')) {
      test(c['name'], () async {
        final items = [
          for (final i in rows(c['items']))
            (
              staffMemberId: i['staffMemberId'] as String,
              source: i['source'] as String,
              key: i['key'] as String,
              dueInCents: i['dueInCents'] as int,
              amountInCents: i['amountInCents'] as int,
            ),
        ];
        final currency = c['currency'] as String;
        expect(PayrollPaymentDigest.canonical(currency, items), c['canonical']);
        expect(
          await PayrollPaymentDigest.digest(currency, items),
          c['expected'],
        );
      });
    }
  });
}
