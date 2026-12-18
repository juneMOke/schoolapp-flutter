import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/cash_register_lock.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/tender_composition.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/sync_engine.dart';
import 'package:school_app_flutter/features/finance/domain/rules/counter_reconciliation.dart';
import 'package:school_app_flutter/features/finance/offline/data/local/finance_local_dao.dart';
import 'package:school_app_flutter/features/finance/offline/data/repositories/finance_offline_repository_impl.dart';
import 'package:school_app_flutter/features/finance/offline/data/sync/payment_sync_models.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/finance_offline_enums.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_payment_use_case.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:uuid/uuid.dart';

import '../../offline_full_db.dart';

class _MockSyncEngine extends Mock implements SyncEngine {}

class _Lock implements CashRegisterLock {
  final Set<String> closed;
  const _Lock(this.closed);

  @override
  Future<Set<String>> closedToday() async => closed;
}

/// L'écriture du guichet v2 (Finances v2 §2.2, §2.3, §2.5) : du frais coché à
/// la ligne locale et au corps du push.
void main() {
  late Database db;
  late FinanceOfflineRepositoryImpl repo;
  const rate = 2850000000; // 2 850 FC pour 1 $

  setUp(() async {
    db = await openFullOfflineDb();
    final syncEngine = _MockSyncEngine();
    when(
      () => syncEngine.flush(),
    ).thenAnswer((_) async => const SyncFlushReport());
    repo = FinanceOfflineRepositoryImpl(
      dao: FinanceLocalDao(db, const IdGenerator(Uuid())),
      idGenerator: const IdGenerator(Uuid()),
      syncEngine: syncEngine,
      now: () => 1000,
    );
  });

  tearDown(() async => db.close());

  RecordCounterPaymentUseCase useCase({Set<String> closed = const {}}) =>
      RecordCounterPaymentUseCase(
        RecordPaymentUseCase(repo, lock: _Lock(closed)),
      );

  CounterPaymentRequest request(
    List<CounterFeeLine> lines, {
    PaymentMethod method = PaymentMethod.cash,
    String? reference,
  }) => CounterPaymentRequest(
    studentId: 's1',
    academicYearId: 'ay-1',
    paidAt: '2026-12-18T10:00:00Z',
    method: method,
    payerFirstName: 'Grace',
    payerLastName: 'Mbuyi',
    payerRelationship: PayerRelationship.sibling,
    mobileMoneyOperator: MobileMoneyOperator.mpesa,
    externalReference: reference,
    lines: lines,
  );

  const minerval = CounterFeeLine(
    feeCode: 'TUITION',
    label: 'Minerval — tranche 1',
    feeCurrency: 'USD',
    amountInCents: 3300,
    paidCurrency: 'CDF',
    rateMicros: rate,
    remainingInCents: 3300,
  );
  const library = CounterFeeLine(
    feeCode: 'LIBRARY',
    label: 'Bibliothèque',
    feeCurrency: 'CDF',
    amountInCents: 8500000,
    paidCurrency: 'USD',
    rateMicros: rate,
    remainingInCents: 8500000,
  );

  Future<Map<String, dynamic>> pushed(String paymentId) async {
    final entry = (await db.query(
      'outbox',
      where: 'aggregate_type = ? AND aggregate_id = ?',
      whereArgs: ['PAYMENT', paymentId],
    )).single;
    return jsonDecode(entry['payload'] as String) as Map<String, dynamic>;
  }

  group('plan (aperçu, rien d’écrit)', () {
    test('A : 33 \$ réglés en francs — 94 000 FC, arrondi −50 FC', () {
      final plan = useCase().plan(request([minerval])).getOrElse(() => throw 0);
      final tender = plan.draft.tenders!.single;
      expect(tender.amountInCents, 9400000);
      expect(tender.currency, 'CDF');
      expect(tender.pivotCurrency, 'USD');
      expect(tender.roundingInCents, -5000);
      expect(plan.draft.allocations.single.amountInCents, 3300);
      expect(plan.collected, [const Money(9400000, 'CDF')]);
      expect(plan.changeGiven, isNull);
    });

    test('A bis : 100 000 FC sur 240 \$ — 35,09 \$ imputés', () {
      final plan = useCase()
          .plan(
            request([
              const CounterFeeLine(
                feeCode: 'TUITION',
                label: 'Minerval',
                feeCurrency: 'USD',
                amountInCents: 10000000,
                amountKind: CounterAmountKind.tendered,
                paidCurrency: 'CDF',
                rateMicros: rate,
                remainingInCents: 24000,
              ),
            ]),
          )
          .getOrElse(() => throw 0);
      expect(plan.draft.allocations.single.amountInCents, 3509);
      expect(plan.draft.tenders!.single.amountInCents, 10000000);
      expect(plan.draft.tenders!.single.roundingInCents, -650);
    });

    test('B : 85 000 FC réglés avec 30 \$ — 500 FC rendus', () {
      final plan = useCase().plan(request([library])).getOrElse(() => throw 0);
      final tender = plan.draft.tenders!.single;
      expect(tender.amountInCents, 3000);
      expect(tender.rateText, '0.000350877193');
      expect(plan.changeGiven, const Money(50000, 'CDF'));
      expect(plan.draft.changeGiven, [const Money(50000, 'CDF')]);
    });

    test('mobile money converti : refusé avant tout', () {
      final result = useCase().plan(
        request([minerval], method: PaymentMethod.mobileMoney),
      );
      expect(
        result.fold((f) => f, (_) => null),
        const CounterRefusalFailure(
          CounterRefusal.mobileMoneyConversionNotAllowed,
        ),
      );
    });

    test('deux taux dans un versement : refusé', () {
      final result = useCase().plan(
        request([
          minerval,
          const CounterFeeLine(
            feeCode: 'LIBRARY',
            label: 'Bibliothèque',
            feeCurrency: 'CDF',
            amountInCents: 8500000,
            paidCurrency: 'USD',
            rateMicros: 2900000000,
            remainingInCents: 8500000,
          ),
        ]),
      );
      expect(result.isLeft(), isTrue);
    });
  });

  test('versement mixte : un reçu, les deux lignes, le rendu, en local et '
      'sur le fil', () async {
    final result = await useCase()(request([minerval, library]));
    final id = result.getOrElse(() => throw result);

    final payment = (await db.query(
      'payments',
      where: 'id = ?',
      whereArgs: [id],
    )).single;
    expect(payment['payer_relationship'], 'SIBLING');
    // L'opérateur n'est gardé que pour un mobile money (avenant A4).
    expect(payment['mobile_money_operator'], isNull);
    expect(jsonDecode(payment['change_given'] as String), [
      {'amountInCents': 50000, 'currency': 'CDF'},
    ]);
    final tenders = await db.query(
      'payment_tenders',
      where: 'payment_id = ?',
      whereArgs: [id],
      orderBy: 'currency',
    );
    expect(tenders.map((t) => t['rounding_in_cents']), [-5000, 0]);
    expect(tenders.map((t) => t['rate_text']), [null, '0.000350877193']);
    expect(
      await db.query(
        'generated_documents',
        where: 'payment_id = ?',
        whereArgs: [id],
      ),
      hasLength(1),
    );

    final body = await pushed(id);
    final wire = body['payment'] as Map<String, dynamic>;
    expect(wire['payerRelationship'], 'SIBLING');
    expect(wire.containsKey('mobileMoneyOperator'), isFalse);
    expect(wire['changeGiven'], [
      {'amountInCents': 50000, 'currency': 'CDF'},
    ]);
    final wireTenders = (wire['tenders'] as List).cast<Map<String, dynamic>>();
    final francs = wireTenders.singleWhere((t) => t['currency'] == 'CDF');
    expect(francs['rate'], 2850.0);
    expect(francs['roundingInCents'], -5000);
    final dollars = wireTenders.singleWhere((t) => t['currency'] == 'USD');
    expect(dollars['rate'], '0.000350877193');
    expect(dollars.containsKey('roundingInCents'), isFalse);

    // Relu de l'outbox à l'identique (rejeu après mise à jour).
    final reread = PaymentAggregateRequest.fromJson(body);
    expect(reread.payment.changeGiven, [const Money(50000, 'CDF')]);
    expect(reread.payment.payerRelationship, 'SIBLING');
    expect(
      reread.payment.tenders.map((t) => (t.rateText, t.roundingInCents)),
      containsAll([(null, -5000), ('0.000350877193', 0)]),
    );
  });

  test('la caisse francs close ne retient pas un rendu en francs', () async {
    final result = await useCase(closed: {'CDF'})(request([library]));
    expect(result.isRight(), isTrue);
  });

  test('la caisse dollars close retient des dollars perçus', () async {
    final result = await useCase(closed: {'USD'})(request([library]));
    expect(
      result.fold((f) => f, (_) => null),
      isA<CashRegisterClosedFailure>(),
    );
  });

  group('mobile money au guichet', () {
    const dollarsByPhone = CounterFeeLine(
      feeCode: 'TUITION',
      label: 'Minerval',
      feeCurrency: 'USD',
      amountInCents: 3300,
      paidCurrency: 'USD',
      remainingInCents: 3300,
    );

    test('sans référence : refusé, rien d’écrit', () async {
      final result = await useCase()(
        request([dollarsByPhone], method: PaymentMethod.mobileMoney),
      );
      expect(
        result.fold((f) => f, (_) => null),
        const CounterRefusalFailure(
          CounterRefusal.mobileMoneyReferenceRequired,
        ),
      );
      expect(await db.query('payments'), isEmpty);
      expect(await db.query('outbox'), isEmpty);
    });

    test('caisse close : jamais retenu ; opérateur et référence écrits et '
        'poussés', () async {
      final result = await useCase(closed: {'USD', 'CDF'})(
        request(
          [dollarsByPhone],
          method: PaymentMethod.mobileMoney,
          reference: '  MP241218.1030.K5  ',
        ),
      );
      final id = result.getOrElse(() => throw result);
      final payment = (await db.query(
        'payments',
        where: 'id = ?',
        whereArgs: [id],
      )).single;
      expect(payment['method'], 'MOBILE_MONEY');
      expect(payment['mobile_money_operator'], 'MPESA');
      expect(payment['external_reference'], 'MP241218.1030.K5');
      expect(payment['change_given'], isNull);

      final wire = (await pushed(id))['payment'] as Map<String, dynamic>;
      expect(wire['method'], 'MOBILE_MONEY');
      expect(wire['mobileMoneyOperator'], 'MPESA');
      expect(wire['externalReference'], 'MP241218.1030.K5');
      expect(wire.containsKey('changeGiven'), isFalse);
    });
  });

  test('un versement v1 garde son juge : même refus qu’avant', () async {
    // 94 000 FC pour 33 $ sans arrondi déclaré : la règle v1 le refuse
    // (1,98 FC d'écart au-delà de la tolérance), en ValidationFailure.
    final result = await repo.recordPayment(
      const RecordPaymentDraft(
        studentId: 's1',
        academicYearId: 'ay-1',
        paidAt: '2026-12-18T10:00:00Z',
        tenders: [
          TenderDraft(
            amountInCents: 9400000,
            currency: 'CDF',
            pivotCurrency: 'USD',
            rateMicros: rate,
          ),
        ],
        allocations: [
          AllocationDraft(
            feeCode: 'TUITION',
            studentChargeLabel: 'Minerval',
            amountInCents: 3300,
            currency: 'USD',
          ),
        ],
      ),
    );
    final failure = result.fold((f) => f, (_) => null);
    expect(failure, isNot(isA<CounterRefusalFailure>()));
    expect(failure, isNotNull);
  });
}
