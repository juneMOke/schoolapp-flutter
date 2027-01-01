import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/staff/local/payroll_settings_seed.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_settings_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/manual_arrear_dao.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_money_dao.dart';
import 'package:school_app_flutter/features/payroll/data/repositories/payroll_online_settings_repository_impl.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_sync_api.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/staff/data/repositories/staff_local_writer.dart';
import 'package:school_app_flutter/features/treasury/data/local/cash_pending_probe_sql.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';

import 'payment_harness.dart';

const _arrears = '/payroll-manual-arrears';

Map<String, dynamic> _delta(String id, String status) => {
  'id': id,
  'reference': 'ARR-202609-01',
  'nature': 'OPENING_BALANCE',
  'originMonth': '2025-06',
  'currency': 'USD',
  'amountPerStaffInCents': 12000,
  'staffMemberIds': ['m-1', 'm-2'],
  'status': status,
  'clientUpdatedAt': '2026-09-01T00:00:00Z',
};

void main() {
  late PaymentHarness h;
  setUp(() async => h = await PaymentHarness.open());

  Future<ManualArrear> find(String id) async =>
      (await h.local.arrears.find(id, schoolId: school))!;

  Future<String> submit({List<String> proofs = const [], String? id}) async =>
      right<String>(
        await h.arrears.submit(
          ManualArrearDraft(
            id: id,
            nature: ManualArrearNature.openingBalance,
            originMonth: '2025-06',
            currency: 'USD',
            amountPerStaffInCents: 12000,
            staffMemberIds: const ['m-1', 'm-2'],
            proofs: [for (final name in proofs) pdf(name)],
          ),
        ),
      );

  Future<void> pulled(String id, String status) => h.local.arrears.applyPulled(
    [ManualArrearDelta.tryParse(_delta(id, status))!],
    schoolId: school,
    nowMs: 1,
  );

  test('soumis : à valider, numéroté à l accusé', () async {
    final id = await submit();
    expect((await find(id)).status, ManualArrearStatus.submitted);
    expect((await find(id)).isNumberPending, isTrue);
    h.server.answer(_arrears, {'manualArrear': _delta(id, 'SUBMITTED')});
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR:acked']);
    final body = h.server.to(_arrears).single.data! as Map;
    expect(body['authorId'], 'u-1');
    expect(body['manualArrear']['staffMemberIds'], ['m-1', 'm-2']);
    expect((await find(id)).reference, 'ARR-202609-01');
  });

  test('avec une preuve, il part en multipart', () async {
    await submit(proofs: ['solde.pdf']);
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR:acked']);
    final form = h.server.to(_arrears).single.data! as FormData;
    expect([for (final f in form.files) f.key], ['manualArrear', 'proofs']);
  });

  test('refusé : la saisie se rouvre et se renvoie sous le même id', () async {
    final id = await submit();
    h.server
      ..refuse(_arrears, 'INVALID_MANUAL_ARREAR')
      ..answer(_arrears, {'manualArrear': _delta(id, 'SUBMITTED')});
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR:failed']);
    expect((await find(id)).status, isNull);
    await submit(id: id);
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR:acked']);
    expect(await h.local.arrears.forSchool(school), hasLength(1));
  });

  test('l approbation renvoie le clientUpdatedAt reçu, tel quel', () async {
    // Des microsecondes : relues puis réécrites, elles pourraient se perdre.
    const seen = '2026-09-01T00:00:00.123456Z';
    await h.local.arrears.applyPulled(
      [
        ManualArrearDelta.tryParse({
          ..._delta('a-1', 'SUBMITTED'),
          'clientUpdatedAt': seen,
        })!,
      ],
      schoolId: school,
      nowMs: 1,
    );
    final arrear = await find('a-1');
    expect(arrear.clientUpdatedAt, seen);
    await h.arrears.recordGesture(
      'a-1',
      PayrollGestureInput(
        PayrollPaymentGestureKind.approve,
        expectedClientUpdatedAt: arrear.clientUpdatedAt,
      ),
    );
    h.server.refuse('/payroll-manual-arrear-gestures', 'PAYMENT_STALE');
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR_GESTURE:failed']);
    final body = h.server.to('/payroll-manual-arrear-gestures').single.data!;
    expect((body as Map)['gesture']['expectedClientUpdatedAt'], seen);
    // Rien n'est approuvé : il attend toujours la direction.
    expect((await find('a-1')).status, ManualArrearStatus.submitted);
    expect((await find('a-1')).gestures.single.syncErrorCode, 'PAYMENT_STALE');
  });

  test('réécrit alors qu il est soumis ailleurs : l état du serveur', () async {
    final id = await submit();
    h.server.refuse(
      _arrears,
      'GESTURE_NOT_APPLICABLE',
      details: {'status': 'SUBMITTED'},
    );
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR:failed']);
    expect((await find(id)).status, ManualArrearStatus.submitted);
    expect((await find(id)).syncErrorCode, 'GESTURE_NOT_APPLICABLE');
  });

  group('preuves', () {
    test('ajoutée après l envoi : sa route, sa fiche et son fichier', () async {
      await pulled('a-1', 'SUBMITTED');
      right<dynamic>(await h.arrears.addProof('a-1', pdf()));
      final proof = (await find('a-1')).proofs.single;
      h.server.answer('$_arrears/a-1/proofs', {
        'manualArrear': {
          ..._delta('a-1', 'SUBMITTED'),
          'proofs': [
            {'id': proof.id, 'contentType': 'application/pdf', 'sizeBytes': 15},
          ],
        },
      });
      expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR_PROOF:acked']);
      final form = h.server.to('$_arrears/a-1/proofs').single.data! as FormData;
      expect([for (final f in form.files) f.key], ['metadata', 'file']);
      expect(
        (await find('a-1')).proofs.single.syncState,
        RecordSyncState.synced,
      );
    });

    test(
      'refusée : elle reste pour dire pourquoi, l arriéré ne bouge pas',
      () async {
        await pulled('a-1', 'APPROVED');
        await h.arrears.addProof('a-1', pdf());
        h.server.refuse('$_arrears/a-1/proofs', 'PROOF_LOCKED');
        expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR_PROOF:failed']);
        final arrear = await find('a-1');
        expect(arrear.status, ManualArrearStatus.approved);
        expect(arrear.proofs.single.syncErrorCode, 'PROOF_LOCKED');
      },
    );

    test(
      'à l envoi, seule celle que nomme details.proofId est retirée',
      () async {
        final id = await submit(proofs: ['un.pdf', 'deux.pdf']);
        final first = (await find(id)).proofs.first;
        h.server
          ..refuse(
            _arrears,
            'PROOF_UNSUPPORTED_TYPE',
            details: {'proofId': first.id},
          )
          ..answer(_arrears, {'manualArrear': _delta(id, 'SUBMITTED')});
        await h.flush();
        await h.flush();
        final form = h.server.to(_arrears).last.data! as FormData;
        expect(form.files.where((f) => f.key == 'proofs'), hasLength(1));
        expect(
          (await find(id)).proofs.where((p) => p.isRefused).map((p) => p.id),
          [first.id],
        );
      },
    );

    test('ses octets : la tablette, sinon le serveur, puis gardés', () async {
      await pulled('a-1', 'APPROVED');
      const proof = PayrollPaymentProof(
        id: 'f-1',
        contentType: 'application/pdf',
        sizeBytes: 2,
      );
      await h.arrears.proofBytes('a-1', proof);
      expect(
        h.server.sent.single.path,
        endsWith('/hr/payroll-manual-arrears/a-1/proofs/f-1'),
      );
      h.server.offline = true;
      expect((await h.arrears.proofBytes('a-1', proof)).isRight(), isTrue);
    });
  });

  test('un geste refusé ne change rien', () async {
    await pulled('a-1', 'APPROVED');
    await h.arrears.recordGesture(
      'a-1',
      const PayrollGestureInput(PayrollPaymentGestureKind.cancelDeclaration),
    );
    h.server.refuse('/payroll-manual-arrear-gestures', 'MANUAL_ARREAR_IN_USE');
    expect(await h.flush(), ['PAYROLL_MANUAL_ARREAR_GESTURE:failed']);
    expect((await find('a-1')).status, ManualArrearStatus.approved);
    expect((await find('a-1')).gestures.single.isRefused, isTrue);
  });

  test('payé par un paiement : mois et arriéré ensemble, le reste baisse, '
      'l annulation passe par la route des versements', () async {
    await pulled('a-1', 'APPROVED');
    await h.freeze('m-1', 5000, of: '2026-07');
    final mixed = PayrollPaymentLine(
      staffMemberId: 'm-1',
      items: [
        ...line('m-1', 5000, key: '2026-07').items,
        ...line(
          'm-1',
          7000,
          key: 'a-1',
          source: PayrollItemSource.manual,
        ).items,
      ],
    );
    await h.local.payments.applyPulled(
      [
        PayrollPaymentDelta.tryParse(
          delta('p-1', 'APPROVED', [mixed], extra: {'kind': 'ARREARS'}),
        )!,
      ],
      schoolId: school,
      nowMs: 1,
    );
    right<dynamic>(
      await h.repository.disburse(
        PayrollPaymentPayoutDraft(
          paymentId: 'p-1',
          staffMemberId: 'm-1',
          items: mixed.items,
          amounts: const [5000, 7000],
          payout: const PayrollPayout(
            mode: PayoutMode.cash,
            signedRegister: true,
          ),
          validationGestureIds: const {'2026-07': 'v-7'},
        ),
      ),
    );
    expect((await find('a-1')).remainingOf('m-1'), 5000);
    expect((await find('a-1')).remainingOf('m-2'), 12000);
    expect((await h.payment('p-1')).remainingInCents, 0);

    // Tant que rien n'est parti, la caisse ne se clôture pas.
    final probe = CashPendingProbeSql(h.db);
    expect(await probe.pendingFor(TreasuryCurrency.usd), 2);
    // L'accusé mêle salaires et arriérés, que `manualArrearId` distingue.
    final manualId = (await h.local.money.manualForSchool(
      school,
    )).single.disbursement.id;
    h.server.answer('/payroll-payment-disbursements', {
      'payment': delta('p-1', 'PAID', [mixed], extra: {'kind': 'ARREARS'}),
      'disbursements': [
        {
          'id': 'd-salaire',
          'month': '2026-07',
          'staffMemberId': 'm-1',
          'validationGestureId': 'v-7',
          'amountInCents': 5000,
          'currency': 'USD',
          'mode': 'CASH',
          'signedRegister': true,
          'paidAt': '2026-09-05T09:00:00Z',
          'paymentId': 'p-1',
        },
        {
          'id': manualId,
          'manualArrearId': 'a-1',
          'staffMemberId': 'm-1',
          'amountInCents': 7000,
          'currency': 'USD',
          'mode': 'CASH',
          'signedRegister': true,
          'paidAt': '2026-09-05T09:00:00Z',
          'paymentId': 'p-1',
        },
      ],
    });
    expect(await h.flush(), ['PAYROLL_PAYMENT_DISBURSEMENT:acked']);
    expect(await probe.pendingFor(TreasuryCurrency.usd), 0);
    // Aucun arriéré rangé en salaire, et l'inverse.
    expect(
      (await h.db.query(
        'payroll_disbursements',
        where: 'id = ?',
        whereArgs: [manualId],
      )),
      isEmpty,
    );

    final manual = (await h.local.money.manualForSchool(school)).single;
    expect(manual.disbursement.month, '2025-06');
    await h.repository.cancelManualDisbursement(manual, 'erreur');
    expect(await probe.pendingFor(TreasuryCurrency.usd), 1);
    expect(await h.flush(), ['PAYROLL_MANUAL_DISBURSEMENT_CANCELLATION:acked']);
    expect(
      h.server.sent.last.path,
      endsWith('/payroll-disbursement-cancellations'),
    );
    expect((await find('a-1')).remainingOf('m-1'), 12000);
  });

  test('les versements d arriérés descendent', () async {
    await pulled('a-1', 'APPROVED');
    await h.local.money.applyManualPulled(
      [
        ManualDisbursementDto.tryParse({
          'id': 'd-1',
          'manualArrearId': 'a-1',
          'staffMemberId': 'm-2',
          'amountInCents': 4000,
          'currency': 'USD',
          'mode': 'BANK',
          'paidAt': '2026-09-02T09:00:00Z',
          'paymentId': 'p-1',
        })!,
      ],
      schoolId: school,
      nowMs: 1,
    );
    expect((await find('a-1')).remainingOf('m-2'), 8000);
    expect(ManualDisbursementDto.tryParse({'id': 'x'}), isNull);
  });

  group('réglages', () {
    Map<String, dynamic> served(int version, {int share = 100}) => {
      'monthlyHoursDivisor': 173,
      'overtimeMultiplierPermille': 1300,
      'allowanceEligibleKinds': ['PERMANENT'],
      'currencyRules': <Object>[],
      'version': version,
      'payments': {
        'defaultSharePercent': share,
        'defaultRoundingSteps': [
          {'currency': 'CDF', 'stepInCents': 5000},
        ],
        'declarationEnabled': true,
        'declarationLimits': [
          {'currency': 'USD', 'limitInCents': 300000},
        ],
        'approvalMethods': [
          {'code': 'WHATSAPP', 'label': 'Par WhatsApp', 'archived': false},
          {'code': 'PHONE', 'label': 'Par téléphone', 'archived': true},
        ],
        'flagReasons': [
          {'code': 'AMOUNT_DIFFERS', 'label': 'Montant', 'archived': false},
        ],
        'arrearsOrder': 'PRIORITY_FIRST',
        'manualArrearNatures': ['OTHER', 'NOUVELLE'],
      },
    };

    test('le bloc se lit, un socle v1 le laisse en place', () async {
      final dao = PayrollSettingsDao(h.db);
      await dao.applySeed(
        PayrollSettingsSeed.tryParse(served(3))!,
        schoolId: school,
        nowMs: 1,
      );
      await dao.applySeed(
        PayrollSettingsSeed.tryParse(
          served(3)
            ..remove('payments')
            ..remove('version'),
        )!,
        schoolId: school,
        nowMs: 2,
      );
      final settings = await dao.read(school);
      final payments = settings.payments;
      expect(settings.version, 3);
      expect(payments.isServed, isTrue);
      expect(payments.roundingStepOf('CDF'), 5000);
      expect(payments.roundingStepOf('USD'), 1);
      expect(payments.declarationLimitOf('USD'), 300000);
      expect(payments.declarationLimitOf('CDF'), isNull);
      expect(payments.activeApprovalMethods.single.code, 'WHATSAPP');
      expect(payments.approvalMethods, hasLength(2));
      expect(payments.arrearsOrder, PayrollArrearsOrder.priorityFirst);
      expect(payments.manualArrearNatures, [ManualArrearNature.other]);
      // L'envoi v1 tait le bloc : le serveur garde sa valeur.
      expect(
        PayrollSettingsDao.toSeed(settings).toJson().containsKey('payments'),
        isFalse,
      );
    });

    test('jamais servi : les défauts du contrat, déclaration coupée', () async {
      final payments = (await PayrollSettingsDao(h.db).read(school)).payments;
      expect(payments.isServed, isFalse);
      expect(payments.declarationEnabled, isFalse);
      expect(payments.roundingStepOf('CDF'), 10000);
      expect(payments.manualArrearMaxMonths, 30);
    });

    test('en ligne, sur la version vue ; une autre en place : rien ne se '
        'rejoue', () async {
      final dao = PayrollSettingsDao(h.db);
      await dao.applySeed(
        PayrollSettingsSeed.tryParse(served(3))!,
        schoolId: school,
        nowMs: 1,
      );
      final repository = PayrollOnlineSettingsRepositoryImpl(
        api: PayrollSyncApi(h.dio),
        dao: dao,
        writer: StaffLocalWriter(currentUser: h.user),
        extras: const {},
      );
      h.server
        ..answer('/payroll-settings', served(4, share: 80))
        ..refuse('/payroll-settings', 'SETTINGS_CHANGED', status: 409);
      final seen = await dao.read(school);
      final saved = await repository.save(seen);
      expect(saved.getOrElse(() => throw 'refusé').version, 4);
      final body = h.server.sent.single.data! as Map;
      expect(body['settings']['expectedVersion'], 3);
      expect(body['settings']['payments']['declarationLimits'], [
        {'currency': 'USD', 'limitInCents': 300000},
      ]);

      final refused = await repository.save(seen);
      expect(
        refused.fold((f) => (f as PayrollPaymentRuleFailure).rule, (_) => null),
        PayrollPaymentRule.settingsChanged,
      );
      expect((await dao.read(school)).payments.defaultSharePercent, 80);
      expect(await h.outbox.pendingAll(), isEmpty);
    });
  });

  test(
    'une preuve se télécharge sous son arriéré, puis se relit sans réseau',
    () async {
      h.server.answer('/proofs/pr-1', 'octets');
      const proof = PayrollPaymentProof(
        id: 'pr-1',
        contentType: 'application/pdf',
        sizeBytes: 6,
      );
      final first = right<List<int>>(
        await h.arrears.proofBytes('arr-1', proof),
      );
      expect(first, isNotEmpty);
      expect(
        h.server.sent.single.path,
        endsWith('/hr/payroll-manual-arrears/arr-1/proofs/pr-1'),
      );
      h.server.offline = true;
      expect(
        right<List<int>>(await h.arrears.proofBytes('arr-1', proof)),
        first,
      );
    },
  );
}
