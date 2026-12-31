import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';

/// Comment un paiement ou un arriéré s'approuve : par la direction, ou déclaré
/// avec l'accord du promoteur — avec ses preuves, et les versements s'ils sont
/// déjà faits.
class PayrollApprovalChoice extends Equatable {
  final bool declared;
  final String? methodCode;
  final String note;
  final List<CapturedDocument> proofs;
  final bool alreadyPaid;

  /// Le jour où l'argent est sorti, `YYYY-MM-DD` ; `null` : aujourd'hui.
  final String? paidOn;
  final PayrollPayoutPlan payouts;

  const PayrollApprovalChoice({
    this.declared = false,
    this.methodCode,
    this.note = '',
    this.proofs = const [],
    this.alreadyPaid = false,
    this.paidOn,
    this.payouts = const PayrollPayoutPlan(rows: []),
  });

  PayrollApprovalChoice copyWith({
    bool? declared,
    String? methodCode,
    String? note,
    List<CapturedDocument>? proofs,
    bool? alreadyPaid,
    String? Function()? paidOn,
    PayrollPayoutPlan? payouts,
  }) => PayrollApprovalChoice(
    declared: declared ?? this.declared,
    methodCode: methodCode ?? this.methodCode,
    note: note ?? this.note,
    proofs: proofs ?? this.proofs,
    alreadyPaid: alreadyPaid ?? this.alreadyPaid,
    paidOn: paidOn == null ? this.paidOn : paidOn(),
    payouts: payouts ?? this.payouts,
  );

  /// Ce qui manque à la déclaration ; `null` : rien, ou aucune déclaration.
  /// [usedInCents] : déjà déclaré sans vérification.
  PayrollPaymentRule? blocker(
    PayrollPaymentSettings settings, {
    required int amountInCents,
    required int usedInCents,
    required int? limitInCents,
    int existingProofs = 0,
  }) {
    if (!declared) return null;
    if (limitInCents != null && usedInCents + amountInCents > limitInCents) {
      return PayrollPaymentRule.declarationLimitExceeded;
    }
    if (methodCode == null) return PayrollPaymentRule.approvalMethodUnknown;
    if (note.trim().length > PayrollPaymentDeclaration.maxNoteLength) {
      return PayrollPaymentRule.invalid;
    }
    if (alreadyPaid && !payouts.isComplete) {
      return payouts.blocker ?? PayrollPaymentRule.signatureRequired;
    }
    return PayrollPaymentChecks.proofsRule(
      proofs,
      required: settings.declarationProofRequired,
      existing: existingProofs,
    );
  }

  /// [newBatchId] : l'envoi groupé d'un mode à référence commune.
  PayrollDeclarationInput input(
    PayrollPaymentSettings settings, {
    required String Function() newBatchId,
  }) {
    final batches = {
      for (final mode in payouts.modes)
        if (payouts.isCommon(mode)) mode: newBatchId(),
    };
    return PayrollDeclarationInput(
      approvalMethodCode: methodCode!,
      approvalMethodLabel: settings.activeApprovalMethods
          .where((method) => method.code == methodCode)
          .firstOrNull
          ?.label,
      note: note.trim().isEmpty ? null : note.trim(),
      proofs: proofs,
      alreadyPaid: !alreadyPaid
          ? null
          : {
              for (final row in payouts.rows)
                row.staffMemberId.toLowerCase(): payouts.payoutOf(
                  row,
                  paidAt: _paidAt,
                  batchId: batches[row.mode],
                ),
            },
    );
  }

  /// Un jour passé se note à midi, à l'heure du poste ; aujourd'hui, à
  /// l'instant de l'envoi.
  String? get _paidAt {
    final day = paidOn;
    return day == null
        ? null
        : DateTime.parse('${day}T12:00:00').toUtc().toIso8601String();
  }

  @override
  List<Object?> get props => [
    declared,
    methodCode,
    note,
    proofs,
    alreadyPaid,
    paidOn,
    payouts,
  ];
}
