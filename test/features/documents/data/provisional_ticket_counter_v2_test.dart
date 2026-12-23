import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/documents/data/local/editique_cache_dao.dart';
import 'package:school_app_flutter/features/documents/data/local/provisional_ticket_dao.dart';
import 'package:school_app_flutter/features/documents/data/repositories/provisional_ticket_repository_impl.dart';
import 'package:school_app_flutter/features/documents/domain/cache/editique_cache_entitlement.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/dao/payment_receipt_lookup_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/receipt/payment_receipt_resolver_impl.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';

import '../../offline_full_db.dart';
import '../domain/ticket/ticket_test_labels.dart';

class _MockFinance extends Mock implements FinanceOfflineRepository {}

class _Entitled implements EditiqueCacheAccess {
  const _Entitled();

  @override
  Future<bool> isEntitled() async => true;
}

/// Le ticket d'un versement du guichet v2, composé depuis la base locale.
void main() {
  late Database db;
  late Database device;
  late ProvisionalTicketRepositoryImpl repository;

  setUp(() async {
    db = await openFullOfflineDb();
    device = await openDeviceTestDb();
    final finance = _MockFinance();
    when(
      () => finance.getCharges(any()),
    ).thenAnswer((_) async => const Right(<LocalStudentCharge>[]));
    repository = ProvisionalTicketRepositoryImpl(
      dao: ProvisionalTicketDao(db),
      finance: finance,
      receipts: PaymentReceiptResolverImpl(
        local: PaymentReceiptLookupDao(db),
        cache: EditiqueCacheDao(device),
        access: const _Entitled(),
        currentUser: CurrentUserContext()..set('u-1', schoolId: 'school-1'),
      ),
    );
  });

  tearDown(() async {
    await db.close();
    await device.close();
  });

  Future<void> seedPayment([Map<String, Object?> extra = const {}]) async {
    await db.insert('payments', {
      'id': 'p-1',
      'client_uuid': 'p-1',
      'student_id': 's-1',
      'academic_year_id': 'y-1',
      'method': 'CASH',
      'paid_at': '2026-12-18T09:30:00.000',
      'payer_first_name': 'Paul',
      'payer_last_name': 'Mbala',
      'receipt_id': 'rc-1',
      'sync_status': 'SYNCED',
      'updated_at': 0,
      ...extra,
    });
    await db.insert('generated_documents', {
      'id': 'doc-1',
      'doc_domain': 'PAYMENT',
      'payment_id': 'p-1',
      'student_id': 's-1',
      'doc_type': 'RC',
      'number': 'CF-RC-2627-000900',
      'status': 'DEFINITIVE',
      'created_at': 10,
    });
  }

  Future<void> allocation(
    String id,
    int amount, {
    String currency = 'CDF',
    String label = 'Minerval',
    String? revisionId,
    String? refundDueId,
  }) => db.insert('payment_allocations', {
    'id': id,
    'client_uuid': id,
    'payment_id': 'p-1',
    'fee_code': label.toUpperCase(),
    'student_charge_label': label,
    'amount_in_cents': amount,
    'currency': currency,
    'revision_id': revisionId,
    'refund_due_id': refundDueId,
  });

  Future<void> tender(
    String id,
    int amount, {
    String currency = 'CDF',
    String? pivot,
    int rateMicros = 1000000,
    String? rateText,
    int rounding = 0,
  }) => db.insert('payment_tenders', {
    'id': id,
    'client_uuid': id,
    'payment_id': 'p-1',
    'amount_in_cents': amount,
    'currency': currency,
    'rate_micros': rateMicros,
    'pivot_currency': pivot ?? currency,
    'rate_text': rateText,
    'rounding_in_cents': rounding,
  });

  Future<TicketReceiptModel> build() async => (await repository.buildForPayment(
    paymentId: 'p-1',
    labels: ticketTestLabels,
  )).getOrElse(() => throw StateError('ticket non composé'));

  group('les lignes de report et de remboursement', () {
    test('comptent dans les soldes, pas sur le reçu', () async {
      await seedPayment();
      await tender('t-1', 5000000);
      await allocation('a-1', 5000000);
      await allocation('a-2', -2000000, label: 'Report', revisionId: 'rev-1');
      await allocation(
        'a-3',
        -1000000,
        label: 'Remboursement',
        refundDueId: 'rd-1',
      );

      final model = await build();

      expect(model.allocations, const [
        TicketAllocationLine(
          label: 'Minerval',
          amountInCents: 5000000,
          currency: 'CDF',
        ),
      ]);
    });
  });

  group('un versement du guichet v2', () {
    test('frais en francs réglé en dollars : taux exact et rendu', () async {
      await seedPayment({
        'change_given':
            '[{"amountInCents":150000,"currency":"CDF",'
            '"cashDay":"2026-12-18","afterClosure":false}]',
      });
      await tender(
        't-1',
        3000,
        currency: 'USD',
        pivot: 'CDF',
        rateMicros: 351,
        rateText: '0.000350877193',
      );
      await allocation('a-1', 8400000);

      final model = await build();
      final out = TicketTextLayout.render(model).join('\n');

      expect(model.tenders.single.rateText, '0.000350877193');
      expect(model.changeGiven, [const Money(150000, 'CDF')]);
      expect(model.advance.isEmpty, isTrue);
      expect(out, contains(r'2 850,00 FC / $'));
      expect(out, contains('Rendu de monnaie'));
    });

    test(
      'mobile money : moyen, opérateur, référence ; lien du payeur',
      () async {
        await seedPayment({
          'method': 'MOBILE_MONEY',
          'mobile_money_operator': 'MPESA',
          'external_reference': 'MP-778',
          'payer_relationship': 'UNCLE',
        });
        await tender('t-1', 6000, currency: 'USD');
        await allocation('a-1', 6000, currency: 'USD');

        final model = await build();

        expect(model.mobileMoneyMethodName, 'Mobile money');
        expect(model.mobileMoneyOperatorName, 'M-Pesa');
        expect(model.externalReference, 'MP-778');
        expect(model.payerRelationshipName, 'Oncle / tante');
      },
    );

    test('une référence hors mobile money ne s imprime pas', () async {
      await seedPayment({'external_reference': 'VIR-12'});
      await tender('t-1', 6000, currency: 'USD');
      await allocation('a-1', 6000, currency: 'USD');

      final model = await build();

      expect(model.mobileMoneyMethodName, isNull);
      expect(model.externalReference, isNull);
    });
  });
}
