import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_refusal.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_state.dart';

const _all = PayrollRights(
  canRead: true,
  canWrite: true,
  canManage: true,
  canDeclare: true,
);

PayrollPayment _payment(
  PayrollPaymentStatus status, {
  PayrollCircuitKind circuit = PayrollCircuitKind.validation,
  PayrollReviewStatus? review,
  List<PayrollPaymentGesture> gestures = const [],
}) => PayrollPayment(
  id: 'p',
  kind: PayrollPaymentKind.salaries,
  currency: 'USD',
  sharePercent: 100,
  roundingStepInCents: 1,
  lines: const [],
  clientUpdatedAt: '2026-09-05T09:00:00Z',
  status: status,
  circuit: circuit,
  reviewStatus: review,
  gestures: gestures,
);

PayrollPaymentGesture _gesture(
  PayrollPaymentGestureKind kind, {
  RecordSyncState state = RecordSyncState.pending,
  bool? needsReceipt,
}) => PayrollPaymentGesture(
  id: 'g-${kind.name}',
  kind: kind,
  at: '2026-09-05T09:00:00Z',
  syncState: state,
  needsReceipt: needsReceipt ?? kind.needsReceipt,
);

void main() {
  Set<PayrollPaymentAction> open(
    PayrollPayment? payment, {
    PayrollRights rights = _all,
    bool online = true,
    bool monthLocked = false,
  }) => {
    for (final action in PayrollPaymentAction.values)
      if (PayrollPaymentPolicy.gate(
            action,
            payment: payment,
            rights: rights,
            online: online,
            monthLocked: monthLocked,
          ) ==
          PayrollActionGate.allowed)
        action,
  };

  group('état × droit × réseau (§1.3)', () {
    const read = PayrollPaymentAction.read;
    test('sans paiement : préparer ou déclarer', () {
      expect(open(null), {
        PayrollPaymentAction.saveDraft,
        PayrollPaymentAction.declare,
        read,
      });
    });

    final table = <PayrollPaymentStatus, Set<PayrollPaymentAction>>{
      PayrollPaymentStatus.draft: {
        PayrollPaymentAction.saveDraft,
        PayrollPaymentAction.submit,
        PayrollPaymentAction.delete,
        PayrollPaymentAction.declare,
      },
      PayrollPaymentStatus.submitted: {
        PayrollPaymentAction.withdraw,
        PayrollPaymentAction.approve,
        PayrollPaymentAction.reject,
      },
      PayrollPaymentStatus.approved: {
        PayrollPaymentAction.disburse,
        PayrollPaymentAction.close,
      },
      PayrollPaymentStatus.rejected: {
        PayrollPaymentAction.correct,
        PayrollPaymentAction.delete,
      },
      PayrollPaymentStatus.paid: {},
      PayrollPaymentStatus.closed: {},
      PayrollPaymentStatus.cancelled: {},
      PayrollPaymentStatus.unknown: {},
    };
    for (final entry in table.entries) {
      test('circuit de validation, ${entry.key.name}', () {
        expect(open(_payment(entry.key)), {...entry.value, read});
      });
    }

    test('hors ligne : ni décision, ni clôture, ni retrait', () {
      expect(open(_payment(PayrollPaymentStatus.submitted), online: false), {
        read,
      });
      expect(open(_payment(PayrollPaymentStatus.approved), online: false), {
        PayrollPaymentAction.disburse,
        read,
      });
    });

    test('déclarer hors ligne demande un mois déjà verrouillé', () {
      const declare = PayrollPaymentAction.declare;
      expect(open(null, online: false), isNot(contains(declare)));
      expect(open(null, online: false, monthLocked: true), contains(declare));
    });

    test('chaque droit n ouvre que les siens', () {
      const read = PayrollRights(canRead: true);
      const manage = PayrollRights(canRead: true, canManage: true);
      for (final status in PayrollPaymentStatus.values) {
        expect(open(_payment(status), rights: read), {
          PayrollPaymentAction.read,
        });
      }
      expect(open(_payment(PayrollPaymentStatus.submitted), rights: manage), {
        PayrollPaymentAction.approve,
        PayrollPaymentAction.reject,
        PayrollPaymentAction.read,
      });
      expect(
        open(
          _payment(PayrollPaymentStatus.paid),
          rights: const PayrollRights(),
        ),
        isEmpty,
      );
    });

    test('vérifier une déclaration', () {
      Set<PayrollPaymentAction> of(
        PayrollPaymentStatus status,
        PayrollReviewStatus review,
      ) => open(
        _payment(
          status,
          circuit: PayrollCircuitKind.declaration,
          review: review,
        ),
      ).difference({read, PayrollPaymentAction.disburse});
      const conform = PayrollPaymentAction.reviewConform;
      const flag = PayrollPaymentAction.reviewFlag;
      const cancel = PayrollPaymentAction.cancelDeclaration;
      const proof = PayrollPaymentAction.addProof;
      const close = PayrollPaymentAction.close;
      expect(of(PayrollPaymentStatus.approved, PayrollReviewStatus.toReview), {
        flag,
        proof,
        close,
      });
      expect(of(PayrollPaymentStatus.paid, PayrollReviewStatus.toReview), {
        conform,
        flag,
        proof,
      });
      expect(of(PayrollPaymentStatus.closed, PayrollReviewStatus.flagged), {
        conform,
        flag,
        cancel,
        proof,
      });
      // Conforme : plus de signalement, plus de preuve.
      expect(
        of(PayrollPaymentStatus.paid, PayrollReviewStatus.conform),
        isEmpty,
      );
      expect(
        of(PayrollPaymentStatus.paid, PayrollReviewStatus.unknown),
        isEmpty,
      );
    });

    test('un geste en vol retient les suivants', () {
      final approving = _payment(
        PayrollPaymentStatus.submitted,
        gestures: [_gesture(PayrollPaymentGestureKind.approve)],
      );
      expect(open(approving), {read});
      expect(
        PayrollPaymentPolicy.gate(
          PayrollPaymentAction.approve,
          payment: approving,
          rights: _all,
          online: true,
        ),
        PayrollActionGate.busy,
      );
    });

    test('verser suit une déclaration faite hors ligne, jamais une qui '
        'attend son accusé', () {
      for (final waits in [false, true]) {
        final declared = _payment(
          PayrollPaymentStatus.approved,
          circuit: PayrollCircuitKind.declaration,
          review: PayrollReviewStatus.toReview,
          gestures: [
            _gesture(PayrollPaymentGestureKind.declare, needsReceipt: waits),
          ],
        );
        expect(open(declared).contains(PayrollPaymentAction.disburse), !waits);
      }
    });

    test('un paiement qui porte de l argent refusé ne se supprime pas', () {
      expect(
        PayrollPaymentPolicy.gate(
          PayrollPaymentAction.delete,
          payment: _payment(PayrollPaymentStatus.draft),
          rights: _all,
          online: true,
          hasRefusedMoney: true,
        ),
        PayrollActionGate.notApplicable,
      );
    });
  });

  group('état montré', () {
    PayrollPaymentStatus resolve(
      PayrollPaymentStatus server,
      List<PayrollPaymentGesture> gestures,
    ) => PayrollPaymentState.resolve(server, gestures).status;

    test('soumettre et corriger avancent sans attendre', () {
      expect(
        resolve(PayrollPaymentStatus.draft, [
          _gesture(PayrollPaymentGestureKind.submit),
        ]),
        PayrollPaymentStatus.submitted,
      );
      expect(
        resolve(PayrollPaymentStatus.rejected, [
          _gesture(PayrollPaymentGestureKind.correct),
          _gesture(PayrollPaymentGestureKind.submit),
        ]),
        PayrollPaymentStatus.submitted,
      );
    });

    test('une approbation en vol n est pas une approbation', () {
      expect(
        resolve(PayrollPaymentStatus.submitted, [
          _gesture(PayrollPaymentGestureKind.approve),
        ]),
        PayrollPaymentStatus.submitted,
      );
    });

    test('refusé, le geste se défait', () {
      expect(
        resolve(PayrollPaymentStatus.draft, [
          _gesture(
            PayrollPaymentGestureKind.submit,
            state: RecordSyncState.failed,
          ),
        ]),
        PayrollPaymentStatus.draft,
      );
    });

    test('un geste dépassé par le serveur ne fait pas reculer', () {
      expect(
        resolve(PayrollPaymentStatus.approved, [
          _gesture(PayrollPaymentGestureKind.submit),
        ]),
        PayrollPaymentStatus.approved,
      );
    });

    test('supprimer cache le paiement', () {
      expect(
        PayrollPaymentState.resolve(PayrollPaymentStatus.draft, [
          _gesture(PayrollPaymentGestureKind.delete),
        ]).isDeleted,
        isTrue,
      );
    });
  });

  test('une valeur inconnue du serveur se lit, sans lever', () {
    expect(PayrollPaymentStatus.fromWire('X'), PayrollPaymentStatus.unknown);
    expect(PayrollPaymentKind.fromWire(null), PayrollPaymentKind.unknown);
    expect(PayrollCircuitKind.fromWire('X'), PayrollCircuitKind.unknown);
    expect(PayrollReviewStatus.fromWire('X'), PayrollReviewStatus.unknown);
    expect(PayrollReviewStatus.fromWire(null), isNull);
    expect(PayrollItemSource.fromWire('X'), PayrollItemSource.unknown);
    expect(
      PayrollPaymentGestureKind.fromWire('X'),
      PayrollPaymentGestureKind.unknown,
    );
    expect(ManualArrearStatus.fromWire('X'), ManualArrearStatus.unknown);
    expect(ManualArrearNature.fromWire('X'), ManualArrearNature.unknown);
  });

  test('un motif libre : 4 à 500 caractères', () {
    expect(PayrollPaymentGestureKind.isReasonValid(' abc '), isFalse);
    expect(PayrollPaymentGestureKind.isReasonValid('abcd'), isTrue);
    expect(PayrollPaymentGestureKind.isReasonValid('a' * 501), isFalse);
  });

  test('aucun refus d un versement n efface quoi que ce soit (§8)', () {
    for (final code in [
      'PAYMENT_NOT_PAYABLE',
      'STAFF_NOT_ON_PAYMENT',
      'DISBURSEMENT_EXCEEDS_BALANCE',
      'PAYROLL_REOPENED_SINCE',
      'SIGNATURE_REQUIRED',
      'INVALID_DISBURSEMENT',
      'PAYMENT_REQUIRED',
    ]) {
      expect(
        PayrollPaymentRefusal.effectOf(code),
        PayrollRefusalEffect.regularize,
        reason: code,
      );
    }
    expect(PayrollPaymentRefusal.effects, hasLength(33));
    expect(PayrollPaymentRefusal.effectOf('INCONNU'), isNull);
  });
}
