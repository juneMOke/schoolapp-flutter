import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/local/payroll_outbox.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_delta.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_proof_sender.dart';
import 'package:school_app_flutter/features/payroll/data/sync/payroll_cancellation_dto.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

import 'payment_harness.dart';

const _cash = PayrollPayout(mode: PayoutMode.cash, signedRegister: true);
const _drafts = '/payroll-payments';
const _gestures = '/payroll-payment-gestures';
const _money = '/payroll-payment-disbursements';
const _declarations = '/payroll-payment-declarations';

void main() {
  late PaymentHarness h;
  setUp(() async => h = await PaymentHarness.open());

  Future<String> save(List<PayrollPaymentLine> lines, {String? id}) async =>
      right<String>(await h.repository.saveDraft(draft(lines, id: id)));

  Future<String> submit(String id) async => right<String>(
    await h.repository.recordGesture(
      id,
      const PayrollGestureInput(
        PayrollPaymentGestureKind.submit,
        linesDigest: 'abc',
      ),
    ),
  );

  /// Un paiement approuvé, descendu du serveur.
  Future<void> approved(
    String id,
    List<PayrollPaymentLine> lines, {
    Map<String, dynamic> extra = const {},
  }) => h.local.payments.applyPulled(
    [PayrollPaymentDelta.tryParse(delta(id, 'APPROVED', lines, extra: extra))!],
    schoolId: school,
    nowMs: 1,
  );

  Future<dynamic> pay(String id, String staff, int amount) async {
    final payment = await h.payment(id);
    return h.repository.disburse(
      PayrollPaymentPayoutDraft(
        paymentId: id,
        staffMemberId: staff,
        items: payment.line(staff)!.items,
        amounts: [amount],
        payout: _cash,
        validationGestureIds: const {month: 'v-1'},
      ),
    );
  }

  group('brouillon et soumission', () {
    test('le brouillon part avant sa soumission, sous sa forme arrêtée, et '
        'le numéro arrive avec l accusé', () async {
      final id = await save([line('m-1', 6000, due: 10000)]);
      await submit(id);
      expect((await h.payment(id)).isNumberPending, isTrue);
      expect((await h.payment(id)).status, PayrollPaymentStatus.submitted);

      h.server.answer(_drafts, {
        'payment': delta(id, 'DRAFT', [line('m-1', 6000, due: 10000)]),
        'lwwOutcome': 'APPLIED',
        'disbursements': <Object>[],
      });
      h.server.answer(_gestures, {
        'payment': delta(id, 'SUBMITTED', [line('m-1', 6000, due: 10000)]),
      });
      expect(await h.flush(), [
        'PAYROLL_PAYMENT:acked',
        'PAYROLL_PAYMENT_GESTURE:acked',
      ]);

      final body = h.server.to(_drafts).single.data! as Map;
      expect(body['authorId'], 'u-1');
      expect(body['payment']['lines'], [
        {
          'staffMemberId': 'm-1',
          'adjusted': false,
          'plannedMode': null,
          'items': [
            {
              'source': 'PAYROLL',
              'month': month,
              'dueInCents': 10000,
              'amountInCents': 6000,
            },
          ],
        },
      ]);
      final gesture = (h.server.to(_gestures).single.data! as Map)['gesture'];
      expect(gesture['kind'], 'SUBMIT');
      expect(gesture['paymentId'], id);
      expect(gesture['linesDigest'], 'abc');

      final payment = await h.payment(id);
      expect(payment.reference, 'PAI-202609-01');
      expect(payment.serverStatus, PayrollPaymentStatus.submitted);
      expect(payment.syncState, RecordSyncState.synced);
    });

    test(
      'hors ligne, rien ne se perd ; le geste attend le brouillon',
      () async {
        final id = await save([line('m-1', 6000)]);
        await submit(id);
        h.server.offline = true;
        expect(await h.flush(), [
          'PAYROLL_PAYMENT:retry',
          'PAYROLL_PAYMENT_GESTURE:blocked',
        ]);
        expect((await h.payment(id)).amountInCents, 6000);
      },
    );

    test('PAYMENT_STALE : brouillon, avec les chiffres du serveur', () async {
      final id = await save([line('m-1', 6000)]);
      await submit(id);
      h.server.refuse(
        _gestures,
        'PAYMENT_STALE',
        details: {
          'lines': [
            {
              'staffMemberId': 'm-1',
              'source': 'PAYROLL',
              'key': month,
              'dueInCents': 4000,
              'amountInCents': 6000,
            },
          ],
        },
      );
      expect((await h.flush()).last, 'PAYROLL_PAYMENT_GESTURE:failed');
      final payment = await h.payment(id);
      expect(payment.status, PayrollPaymentStatus.draft);
      expect(payment.lastRefusal!.syncErrorCode, 'PAYMENT_STALE');
      final seen = payment.lastRefusal!.refusal!;
      expect(seen.lines.single.dueInCents, 4000);
      expect(seen.lines.single.key, month);
      expect(seen.staffMemberIds, {'m-1'});
    });

    test('un brouillon refusé retient sa soumission, pas les autres', () async {
      final id = await save([line('m-1', 6000)]);
      await submit(id);
      final other = await save([line('m-9', 5000)]);
      h.server
        ..refuse(_drafts, 'INVALID_PAYMENT', details: {'field': 'lines'})
        ..answer(_drafts, <String, dynamic>{});
      expect(await h.flush(), [
        'PAYROLL_PAYMENT:failed',
        'PAYROLL_PAYMENT_GESTURE:failed',
        'PAYROLL_PAYMENT:acked',
      ]);
      expect(h.server.to(_gestures), isEmpty);
      expect((await h.payment(id)).status, PayrollPaymentStatus.draft);
      expect((await h.payment(other)).syncState, RecordSyncState.synced);
    });

    test('un paiement pas encore remonté fait attendre, sans échec', () async {
      await approved('p-1', [line('m-1', 6000)]);
      await pay('p-1', 'm-1', 6000);
      h.server.refuse(_money, 'PAYROLL_PAYMENT_NOT_YET_SYNCED', status: 409);
      expect(await h.flush(), ['PAYROLL_PAYMENT_DISBURSEMENT:blocked']);
    });

    test(
      'la soumission attend les éléments du mois, jamais ceux d un autre',
      () async {
        Future<void> variables(String of) => h.db.insert('outbox', {
          'id': 'PAYROLL_VARIABLES:$of',
          'aggregate_type': PayrollOutbox.variables,
          'aggregate_id': PayrollOutbox.monthKey(of),
          'operation': 'upsert',
          'payload': '{"authorId":"u-1"}',
          'school_id': school,
          'created_at': 1,
        });
        await variables('2026-07');
        final id = await save([line('m-1', 6000)]);
        h.server.answer(_drafts, <String, dynamic>{});
        expect(await h.flush(), ['PAYROLL_PAYMENT:acked']);
        await variables(month);
        await submit(id);
        expect(await h.flush(), ['PAYROLL_PAYMENT_GESTURE:blocked']);
      },
    );

    test('un second paiement du mois attend le premier, dont il compte la '
        'réserve', () async {
      await approved('p-1', [line('m-1', 6000)]);
      await h.repository.recordGesture(
        'p-1',
        const PayrollGestureInput(
          PayrollPaymentGestureKind.close,
          reason: 'fin de mois',
        ),
      );
      final second = await save([line('m-1', 4000)]);
      await submit(second);
      h.server.offline = true;
      expect((await h.flush()).last, 'PAYROLL_PAYMENT_GESTURE:blocked');
    });

    test(
      'supprimer un brouillon que le serveur a refusé se règle ici',
      () async {
        final id = await save([line('m-1', 6000)]);
        h.server.refuse(_drafts, 'INVALID_PAYMENT');
        await h.flush();
        await h.repository.recordGesture(
          id,
          const PayrollGestureInput(PayrollPaymentGestureKind.delete),
        );
        expect(await h.flush(), ['PAYROLL_PAYMENT_GESTURE:acked']);
        expect(h.server.to(_gestures), isEmpty);
        expect((await h.payment(id)).isDeleted, isTrue);
      },
    );
  });

  group('décision de la direction', () {
    test('sans accusé, rien n est approuvé ; droit manquant : le geste est '
        'défait', () async {
      await h.local.payments.applyPulled(
        [
          PayrollPaymentDelta.tryParse(
            delta('p-1', 'SUBMITTED', [line('m-1', 6000)]),
          )!,
        ],
        schoolId: school,
        nowMs: 1,
      );
      await h.repository.recordGesture(
        'p-1',
        const PayrollGestureInput(PayrollPaymentGestureKind.approve),
      );
      expect((await h.payment('p-1')).status, PayrollPaymentStatus.submitted);
      expect((await h.payment('p-1')).pendingGesture, isNotNull);

      h.server.refuse(_gestures, 'PAYMENT_GESTURE_FORBIDDEN', status: 403);
      expect(await h.flush(), ['PAYROLL_PAYMENT_GESTURE:failed']);
      final payment = await h.payment('p-1');
      expect(payment.pendingGesture, isNull);
      expect(payment.status, PayrollPaymentStatus.submitted);
    });

    test('l état a changé ailleurs : celui du serveur s affiche', () async {
      await approved('p-1', [line('m-1', 6000)]);
      await h.repository.recordGesture(
        'p-1',
        const PayrollGestureInput(
          PayrollPaymentGestureKind.close,
          reason: 'fin de mois',
        ),
      );
      h.server.refuse(
        _gestures,
        'GESTURE_NOT_APPLICABLE',
        details: {'status': 'PAID'},
      );
      await h.flush();
      expect((await h.payment('p-1')).status, PayrollPaymentStatus.paid);
    });
  });

  group('verser : l argent sorti n est jamais effacé', () {
    setUp(() async {
      await approved('p-1', [line('m-1', 6000), line('m-2', 5000)]);
      await h.freeze('m-1', 10000);
      await h.freeze('m-2', 5000);
    });

    test(
      'hors ligne, le reste baisse aussitôt, et ne se dépasse pas',
      () async {
        right<dynamic>(await pay('p-1', 'm-1', 4000));
        final payment = await h.payment('p-1');
        expect(payment.line('m-1')!.paidInCents, 4000);
        expect(payment.line('m-1')!.remainingInCents, 2000);
        final refused = await pay('p-1', 'm-1', 2001);
        expect(
          refused.fold(
            (f) => (f as PayrollPaymentRuleFailure).rule,
            (_) => null,
          ),
          PayrollPaymentRule.exceedsBalance,
        );
        expect(await h.salaries.forSchool(school), hasLength(1));
      },
    );

    test(
      'un versement v1 entame le net : le paiement ne le dépasse pas',
      () async {
        await h.db.insert('payroll_disbursements', {
          'id': 'v1',
          'school_id': school,
          'month': month,
          'staff_member_id': 'm-1',
          'validation_gesture_id': 'v-1',
          'amount_in_cents': 7000,
          'currency': 'USD',
          'mode': 'CASH',
          'paid_at': '2026-09-01T00:00:00Z',
        });
        expect((await pay('p-1', 'm-1', 6000)).isLeft(), isTrue);
        expect((await pay('p-1', 'm-1', 3000)).isRight(), isTrue);
      },
    );

    test('un refus ne touche que son agent, garde le montant, et se rattache '
        'sous le même identifiant', () async {
      await pay('p-1', 'm-1', 6000);
      await pay('p-1', 'm-2', 5000);
      h.server
        ..refuse(_money, 'PAYMENT_NOT_PAYABLE')
        ..answer(_money, <String, dynamic>{});
      expect(await h.flush(), [
        'PAYROLL_PAYMENT_DISBURSEMENT:failed',
        'PAYROLL_PAYMENT_DISBURSEMENT:acked',
      ]);
      final rows = await h.salaries.forSchool(school);
      expect(rows, hasLength(2));
      final refused = rows.singleWhere((d) => d.staffMemberId == 'm-1');
      expect(refused.needsRegularization, isTrue);
      expect(refused.amount.amountInCents, 6000);
      expect(refused.syncErrorCode, 'PAYMENT_NOT_PAYABLE');

      await approved('p-2', [line('m-1', 6000)]);
      right<dynamic>(
        await h.repository.reattach(
          {refused.id},
          paymentId: 'p-2',
          validationGestureIds: const {month: 'v-2'},
        ),
      );
      h.server.answers.clear();
      expect(await h.flush(), ['PAYROLL_PAYMENT_DISBURSEMENT:acked']);
      final body = (h.server.to(_money).last.data! as Map)['disbursement'];
      expect(body['paymentId'], 'p-2');
      expect(body.containsKey('entryId'), isFalse);
      expect(body['items'], [
        {
          'id': refused.id,
          'source': 'PAYROLL',
          'month': month,
          'validationGestureId': 'v-2',
          'amountInCents': 6000,
        },
      ]);
      expect(await h.salaries.forSchool(school), hasLength(2));
    });

    test(
      'annulé avant l envoi : le versement part, puis son annulation',
      () async {
        await pay('p-1', 'm-1', 6000);
        final paid = (await h.salaries.forSchool(school)).single;
        await h.salaries.cancel(
          PayrollCancellationRequestDto(
            cancellationId: 'c-1',
            targetId: paid.id,
            reason: 'erreur',
            clientRecordedAt: '2026-09-05T10:00:00Z',
            authorId: 'u-1',
          ),
          month: month,
          staffMemberId: 'm-1',
          schoolId: school,
          nowMs: h.now.millisecondsSinceEpoch + 1,
        );
        expect(await h.flush(), [
          'PAYROLL_PAYMENT_DISBURSEMENT:acked',
          'PAYROLL_DISBURSEMENT_CANCELLATION:acked',
        ]);
        expect((await h.payment('p-1')).line('m-1')!.remainingInCents, 6000);
      },
    );

    test('abandonné sans réponse : l annulation attend, au lieu de laisser '
        'l argent vivant au serveur', () async {
      await pay('p-1', 'm-1', 6000);
      final paid = (await h.salaries.forSchool(school)).single;
      await h.outbox.markSyncError(
        (await h.outbox.pendingAll()).single.id,
        'poison',
      );
      await h.salaries.cancel(
        PayrollCancellationRequestDto(
          cancellationId: 'c-1',
          targetId: paid.id,
          reason: 'erreur',
          clientRecordedAt: '2026-09-05T10:00:00Z',
          authorId: 'u-1',
        ),
        month: month,
        staffMemberId: 'm-1',
        schoolId: school,
        nowMs: h.now.millisecondsSinceEpoch + 1,
      );
      expect(await h.flush(), ['PAYROLL_DISBURSEMENT_CANCELLATION:blocked']);
    });

    test('versé après la clôture : accepté, et marqué', () async {
      await pay('p-1', 'm-1', 6000);
      final paid = (await h.salaries.forSchool(school)).single;
      h.server.answer(_money, {
        'payment': delta('p-1', 'CLOSED', [line('m-1', 6000)]),
        'disbursements': [
          {
            'id': paid.id,
            'month': month,
            'staffMemberId': 'm-1',
            'validationGestureId': 'v-1',
            'amountInCents': 6000,
            'currency': 'USD',
            'mode': 'CASH',
            'paidAt': paid.paidAt,
            'paymentId': 'p-1',
            'afterClosing': true,
          },
        ],
      });
      await h.flush();
      final after = (await h.salaries.forSchool(school)).single;
      expect(after.afterClosing, isTrue);
      expect(after.paymentId, 'p-1');
      expect(after.syncState, RecordSyncState.synced);
    });
  });

  group('déclarer', () {
    Future<String> declare(
      List<PayrollPaymentLine> lines, {
      String? id,
      bool paid = true,
      bool needsReceipt = false,
      List<String> proofs = const ['accord.pdf'],
    }) async {
      final gestureId = right<String>(
        await h.repository.declare(
          draft(lines, id: id),
          PayrollDeclarationInput(
            approvalMethodCode: 'WHATSAPP',
            note: 'vu hier',
            proofs: [for (final name in proofs) pdf(name)],
            alreadyPaid: paid
                ? {for (final line in lines) line.staffMemberId: _cash}
                : null,
          ),
          gesture: const PayrollGestureInput(
            PayrollPaymentGestureKind.declare,
            linesDigest: 'abc',
          ),
          needsReceipt: needsReceipt,
          validationGestureIds: const {},
        ),
      );
      final rows = await h.db.query(
        'payroll_payment_gestures',
        where: 'id = ?',
        whereArgs: [gestureId],
      );
      return rows.single['owner_id']! as String;
    }

    Map<String, dynamic> partOf(FormData form) {
      // Le JSON est une partie de texte : relue de ses octets.
      final part = form.files.firstWhere((f) => f.key == 'declaration').value;
      expect(part.contentType.toString(), startsWith('application/json'));
      return h.declarations.removeAt(0);
    }

    test(
      'tout part ensemble, preuves dans l ordre de leurs identifiants',
      () async {
        h.captureDeclarations();
        final id = await declare(
          [line('m-1', 6000)],
          proofs: ['a.pdf', 'b.pdf'],
        );
        expect((await h.payment(id)).status, PayrollPaymentStatus.approved);
        h.server.answer(_declarations, {
          'payment': delta(
            id,
            'PAID',
            [line('m-1', 6000)],
            extra: {'circuit': 'DECLARATION', 'reviewStatus': 'TO_REVIEW'},
          ),
        });
        expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:acked']);

        final form = h.server.to(_declarations).single.data! as FormData;
        final files = [
          for (final file in form.files)
            if (file.key == 'proofs') file.value.filename,
        ];
        expect(files, ['a.pdf', 'b.pdf']);
        final wire = partOf(form);
        expect(wire['authorId'], 'u-1');
        final declaration = wire['declaration'] as Map;
        expect(declaration['payment']['id'], id);
        expect(declaration['alreadyPaid'], isTrue);
        expect(declaration['proofIds'], hasLength(2));
        expect(declaration['disbursements'], hasLength(1));
        // Le mois se verrouille par la déclaration : elle est sa validation.
        expect(
          declaration['disbursements'][0]['items'][0]['validationGestureId'],
          declaration['gestureId'],
        );
        final payment = await h.payment(id);
        expect(payment.reviewStatus, PayrollReviewStatus.toReview);
        expect(
          (await h.salaries.forSchool(school)).single.syncState,
          RecordSyncState.synced,
        );
      },
    );

    test(
      'mois pas encore verrouillé : rien n est approuvé avant l accusé',
      () async {
        final id = await declare(
          [line('m-1', 6000)],
          needsReceipt: true,
          paid: false,
        );
        expect((await h.payment(id)).status, PayrollPaymentStatus.draft);
      },
    );

    test('refusée : brouillon, argent à régulariser ; redéclarée, c est le '
        'même argent', () async {
      final id = await declare([line('m-1', 6000)]);
      final before = (await h.salaries.forSchool(school)).single;
      h.server
        ..refuse(
          _declarations,
          'DECLARATION_LIMIT_EXCEEDED',
          details: {'limitInCents': 5000, 'unreviewedInCents': 0},
        )
        ..answer(_declarations, <String, dynamic>{});
      expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:failed']);
      final payment = await h.payment(id);
      expect(payment.status, PayrollPaymentStatus.draft);
      expect(payment.lastRefusal!.refusal!.limitInCents, 5000);
      final refused = (await h.salaries.forSchool(school)).single;
      expect(refused.needsRegularization, isTrue);
      expect(refused.amount.amountInCents, 6000);

      // Un autre montant ferait disparaître l'argent remis : refusé.
      final changed = await h.repository.declare(
        draft([line('m-1', 5000)], id: id),
        const PayrollDeclarationInput(
          approvalMethodCode: 'WHATSAPP',
          alreadyPaid: {'m-1': _cash},
        ),
        gesture: const PayrollGestureInput(PayrollPaymentGestureKind.declare),
        needsReceipt: false,
        validationGestureIds: const {},
      );
      expect(
        changed.fold((f) => (f as PayrollPaymentRuleFailure).rule, (_) => null),
        PayrollPaymentRule.refusedMoney,
      );

      await declare([line('m-1', 6000)], id: id, proofs: const []);
      expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:acked']);
      final after = (await h.salaries.forSchool(school)).single;
      expect(after.id, before.id);
      expect(after.paidAt, before.paidAt);
      expect(after.syncState, RecordSyncState.synced);
    });

    test('un versement posé derrière une déclaration refusée ne part pas, et '
        'reste à régulariser', () async {
      final id = await declare([line('m-1', 6000)], paid: false);
      await h.freeze('m-1', 10000);
      right<dynamic>(await pay(id, 'm-1', 6000));
      h.server.refuse(_declarations, 'DECLARATION_DISABLED');
      expect(await h.flush(), [
        'PAYROLL_PAYMENT_DECLARATION:failed',
        'PAYROLL_PAYMENT_DISBURSEMENT:failed',
      ]);
      expect(h.server.to(_money), isEmpty);
      final money = (await h.salaries.forSchool(school)).single;
      expect(money.needsRegularization, isTrue);
      expect(money.amount.amountInCents, 6000);
    });

    test(
      'une preuve refusée se retire, la déclaration repart sans elle',
      () async {
        final id = await declare([line('m-1', 6000)]);
        h.server
          ..refuse(_declarations, 'PROOF_UNSUPPORTED_TYPE')
          ..answer(_declarations, <String, dynamic>{});
        expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:retry']);
        expect((await h.payment(id)).status, PayrollPaymentStatus.approved);
        expect((await h.payment(id)).proofs.single.isRefused, isTrue);
        expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:acked']);
        final form = h.server.to(_declarations).last.data! as FormData;
        expect(form.files.where((f) => f.key == 'proofs'), isEmpty);
      },
    );

    test(
      'octets perdus : la preuve le dit, l argent part quand même',
      () async {
        final id = await declare([line('m-1', 6000)]);
        await h.blobs.delete((await h.payment(id)).proofs.single.id);
        expect(await h.flush(), ['PAYROLL_PAYMENT_DECLARATION:acked']);
        expect(
          (await h.payment(id)).proofs.single.syncErrorCode,
          PayrollProofSender.bytesLostCode,
        );
      },
    );

    test(
      'abandonnée sans réponse, une déclaration n est pas refusée',
      () async {
        final id = await declare([line('m-1', 6000)]);
        await h.outbox.markSyncError(
          (await h.outbox.pendingAll()).single.id,
          'poison',
        );
        final payment = await h.payment(id);
        expect(payment.status, PayrollPaymentStatus.approved);
        expect(payment.pendingGesture, isNotNull);
      },
    );

    test(
      'une preuve ajoutée après coup : son refus ne touche qu elle',
      () async {
        await approved(
          'p-1',
          [line('m-1', 6000)],
          extra: {'circuit': 'DECLARATION', 'reviewStatus': 'TO_REVIEW'},
        );
        right<dynamic>(await h.repository.addProof('p-1', pdf()));
        h.server.refuse('/payroll-payments/p-1/proofs', 'PROOF_LOCKED');
        expect(await h.flush(), ['PAYROLL_PAYMENT_PROOF:failed']);
        final form =
            h.server.to('/payroll-payments/p-1/proofs').single.data!
                as FormData;
        expect([for (final f in form.files) f.key], ['metadata', 'file']);
        final payment = await h.payment('p-1');
        expect(payment.status, PayrollPaymentStatus.approved);
        expect(payment.proofs.single.isRefused, isTrue);
      },
    );
  });

  group('descente', () {
    Future<void> pull(Map<String, dynamic> raw) => h.local.payments.applyPulled(
      [PayrollPaymentDelta.tryParse(raw)!],
      schoolId: school,
      nowMs: 1,
    );

    test('un brouillon encore en file garde son contenu', () async {
      await pull(delta('p-1', 'DRAFT', [line('m-1', 6000)]));
      await save([line('m-1', 7000)], id: 'p-1');
      await pull(delta('p-1', 'DRAFT', [line('m-1', 6000)]));
      expect((await h.payment('p-1')).amountInCents, 7000);

      // Soumis ailleurs : refusé, la version du serveur reprend sa place.
      h.server.refuse(
        _drafts,
        'GESTURE_NOT_APPLICABLE',
        details: {'status': 'SUBMITTED'},
      );
      await h.flush();
      final payment = await h.payment('p-1');
      expect(payment.amountInCents, 6000);
      expect(payment.status, PayrollPaymentStatus.submitted);
    });

    test('les valeurs inconnues se lisent, et ne se perdent pas', () async {
      await pull(
        delta(
          'p-1',
          'SUSPENDED',
          [line('m-1', 6000)],
          extra: {'circuit': 'AUTRE', 'reviewStatus': 'EN_COURS'},
        ),
      );
      final payment = await h.payment('p-1');
      expect(payment.status, PayrollPaymentStatus.unknown);
      expect(payment.reviewStatus, PayrollReviewStatus.unknown);
      final row = (await h.db.query('payroll_payments')).single;
      expect(row['status'], 'SUSPENDED');
      expect(jsonDecode(row['server_payload']! as String)['id'], 'p-1');
    });

    test(
      'supprimé au serveur ; une version plus ancienne ne revient pas',
      () async {
        await pull(
          delta(
            'p-1',
            'DRAFT',
            [line('m-1', 6000)],
            extra: {
              'deletedAt': '2026-09-02T00:00:00Z',
              'serverUpdatedAt': '2026-09-02T00:00:00Z',
            },
          ),
        );
        await pull(
          delta(
            'p-1',
            'DRAFT',
            [line('m-1', 6000)],
            extra: {'serverUpdatedAt': '2026-09-01T00:00:00Z'},
          ),
        );
        expect((await h.payment('p-1')).isDeleted, isTrue);
        final book = (await h.repository.load()).getOrElse(() => throw 'x');
        expect(book.payments, isEmpty);
      },
    );

    test('une ligne illisible écarte tout le paiement', () {
      final raw = delta('p-1', 'APPROVED', [line('m-1', 1), line('m-2', 1)]);
      ((raw['lines'] as List)[1] as Map).remove('staffMemberId');
      expect(PayrollPaymentDelta.tryParse(raw), isNull);
    });
  });
}
