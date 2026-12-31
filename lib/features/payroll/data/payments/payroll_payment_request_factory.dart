import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/data/payments/payroll_payment_wire.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Traduit une saisie de paiement en ce qui s'écrit et en ce qui partira :
/// identifiants neufs, auteur et horloge estampillés à la saisie.
class PayrollPaymentRequestFactory {
  final String authorId;
  final String schoolId;

  /// Instant UTC ISO-8601 de la saisie.
  final String stamp;
  final IdGenerator _ids;

  const PayrollPaymentRequestFactory({
    required this.authorId,
    required this.schoolId,
    required this.stamp,
    required IdGenerator ids,
  }) : _ids = ids;

  String newId() => _ids.newId();

  PayrollPayment payment(
    PayrollPaymentDraft draft, {
    PayrollDeclarationInput? declaration,
  }) => PayrollPayment(
    id: draft.id ?? newId(),
    kind: draft.kind,
    month: draft.kind == PayrollPaymentKind.salaries ? draft.month : null,
    currency: draft.currency,
    sharePercent: draft.sharePercent,
    roundingStepInCents: draft.roundingStepInCents,
    lines: draft.lines,
    clientUpdatedAt: stamp,
    circuit: declaration == null
        ? PayrollCircuitKind.validation
        : PayrollCircuitKind.declaration,
    reviewStatus: declaration == null ? null : PayrollReviewStatus.toReview,
    declaration: declaration == null
        ? null
        : PayrollPaymentDeclaration(
            approvalMethodCode: declaration.approvalMethodCode,
            approvalMethodLabel: declaration.approvalMethodLabel,
            note: blankToNull(declaration.note),
            alreadyPaid: declaration.alreadyPaid != null,
          ),
  );

  PayrollPaymentGesture gesture(
    PayrollGestureInput input, {
    bool? needsReceipt,
  }) => PayrollPaymentGesture(
    id: newId(),
    kind: input.kind,
    at: stamp,
    authorId: authorId,
    reason: input.reason,
    flagReasonCode: input.flagReasonCode,
    needsReceipt: needsReceipt ?? input.kind.needsReceipt,
    syncState: RecordSyncState.pending,
  );

  PayrollEnvelope gestureRequest(
    PayrollPaymentGesture gesture,
    PayrollGestureInput input, {
    required String ownerField,
    required String ownerId,
  }) => PayrollEnvelope(
    name: PayrollPaymentWire.gesture,
    authorId: authorId,
    body: PayrollPaymentBodies.gesture(
      gestureId: gesture.id,
      ownerField: ownerField,
      ownerId: ownerId,
      kind: gesture.kind,
      clientRecordedAt: stamp,
      reason: input.reason,
      flagReasonCode: input.flagReasonCode,
      linesDigest: input.linesDigest,
      payrollExpected: input.payrollExpected,
      expectedClientUpdatedAt: input.expectedClientUpdatedAt,
    ),
  );

  PayrollEnvelope declarationRequest(
    PayrollPayment payment,
    PayrollPaymentGesture gesture,
    PayrollGestureInput input, {
    required List<PayrollMoneyPart> parts,
    required List<String> proofIds,
  }) {
    final byAgent = <String, List<PayrollMoneyPart>>{};
    for (final part in parts) {
      (byAgent[part.disbursement.staffMemberId] ??= []).add(part);
    }
    final declaration = payment.declaration!;
    return PayrollEnvelope(
      name: PayrollPaymentWire.declarationPart,
      authorId: authorId,
      body: {
        'gestureId': gesture.id,
        PayrollPaymentWire.payment: PayrollPaymentBodies.draft(payment),
        'approvalMethodCode': declaration.approvalMethodCode,
        'note': declaration.note,
        'linesDigest': input.linesDigest,
        'payrollExpected': PayrollPaymentBodies.fingerprint(
          input.payrollExpected,
        ),
        'alreadyPaid': declaration.alreadyPaid,
        if (declaration.alreadyPaid)
          PayrollPaymentWire.disbursements: [
            for (final agent in byAgent.values)
              PayrollPaymentBodies.disbursement(
                paymentId: payment.id,
                parts: agent,
              ),
          ],
        PayrollPaymentWire.proofIds: proofIds,
      },
    );
  }

  PayrollEnvelope disbursementRequest(
    String paymentId,
    List<PayrollMoneyPart> parts, {
    required String entryId,
  }) => PayrollEnvelope(
    name: PayrollPaymentWire.disbursement,
    authorId: authorId,
    body: {
      ...PayrollPaymentBodies.disbursement(paymentId: paymentId, parts: parts),
      // Local, retiré à l'envoi : l'entrée que portent ces versements.
      'entryId': entryId,
    },
  );

  /// Un versement par élément. Seuls les champs du mode choisi partent.
  List<PayrollMoneyPart> money({
    required String paymentId,
    required String staffMemberId,
    required List<PayrollPaymentItem> items,
    required List<int> amounts,
    required String currency,
    required PayrollPayout payout,
    required Map<String, String> validations,
    String fallbackValidation = '',
  }) {
    final mobile = payout.mode == PayoutMode.mobileMoney;
    final bank = payout.mode == PayoutMode.bank;
    final cash = payout.mode == PayoutMode.cash;
    return [
      for (final (index, item) in items.indexed)
        PayrollMoneyPart(
          source: item.source,
          key: item.key,
          disbursement: PayrollDisbursement(
            id: newId(),
            month: item.source == PayrollItemSource.manual ? '' : item.key,
            staffMemberId: staffMemberId,
            validationGestureId: item.source == PayrollItemSource.manual
                ? ''
                : validations[item.key] ?? fallbackValidation,
            amount: Money(amounts[index], currency),
            mode: payout.mode,
            operator: mobile ? payout.operator : null,
            payoutPhone: mobile ? blankToNull(payout.payoutPhone) : null,
            reference: cash
                ? null
                : blankToNull(payout.reference)?.toUpperCase(),
            bankName: bank ? blankToNull(payout.bankName) : null,
            bankAccount: bank ? blankToNull(payout.bankAccount) : null,
            signedRegister: cash && payout.signedRegister,
            batchId: cash ? null : payout.batchId,
            paymentId: paymentId,
            paidAt: payout.paidAt ?? stamp,
            syncState: RecordSyncState.pending,
          ),
        ),
    ];
  }

  /// L'argent d'une déclaration « déjà payée ». Celui d'une déclaration
  /// refusée est **le même argent** : il garde ses identifiants. `null` : un
  /// versement refusé ne se retrouve pas dans la nouvelle saisie — il doit
  /// d'abord se régulariser, jamais disparaître.
  List<PayrollMoneyPart>? declaredMoney(
    PayrollPayment payment,
    PayrollDeclarationInput declaration, {
    required String gestureId,
    required Map<String, String> validations,
    required List<PayrollMoneyPart> refused,
  }) {
    final paid = declaration.alreadyPaid;
    if (paid == null) return const [];
    final left = [...refused];
    final parts = <PayrollMoneyPart>[];
    for (final line in payment.lines) {
      final fresh = money(
        paymentId: payment.id,
        staffMemberId: line.staffMemberId,
        items: line.items,
        amounts: [for (final item in line.items) item.amountInCents],
        currency: payment.currency,
        payout: paid[line.staffMemberId.toLowerCase()]!,
        validations: validations,
        fallbackValidation: gestureId,
      );
      for (final part in fresh) {
        final index = left.indexWhere(
          (r) =>
              r.source == part.source &&
              r.key == part.key &&
              r.disbursement.staffMemberId.toLowerCase() ==
                  line.staffMemberId.toLowerCase(),
        );
        if (index < 0) {
          parts.add(part);
          continue;
        }
        final before = left.removeAt(index).disbursement;
        if (before.amount != part.disbursement.amount) return null;
        parts.add(
          PayrollMoneyPart(
            source: part.source,
            key: part.key,
            disbursement: _with(
              part.disbursement,
              id: before.id,
              paidAt: before.paidAt,
            ),
          ),
        );
      }
    }
    return left.isEmpty ? parts : null;
  }

  /// Le même versement, rattaché à un paiement en vigueur.
  PayrollMoneyPart underPayment(
    PayrollMoneyPart part,
    String paymentId,
    Map<String, String> validations,
  ) => PayrollMoneyPart(
    source: part.source,
    key: part.key,
    disbursement: _with(
      part.disbursement,
      paymentId: paymentId,
      validationGestureId: part.isManual ? '' : validations[part.key],
    ),
  );

  static PayrollDisbursement _with(
    PayrollDisbursement d, {
    String? id,
    String? paidAt,
    String? paymentId,
    String? validationGestureId,
  }) => PayrollDisbursement(
    id: id ?? d.id,
    month: d.month,
    staffMemberId: d.staffMemberId,
    validationGestureId: validationGestureId ?? d.validationGestureId,
    amount: d.amount,
    mode: d.mode,
    operator: d.operator,
    payoutPhone: d.payoutPhone,
    reference: d.reference,
    bankName: d.bankName,
    bankAccount: d.bankAccount,
    signedRegister: d.signedRegister,
    batchId: d.batchId,
    paymentId: paymentId ?? d.paymentId,
    paidAt: paidAt ?? d.paidAt,
    authorName: d.authorName,
    syncState: RecordSyncState.pending,
  );

  static String? blankToNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
