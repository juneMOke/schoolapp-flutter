import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';

/// La saisie d'un arriéré créé à la main : les agents, puis la nature, le
/// montant de chacun, le mois et les preuves.
class PayrollManualArrearForm extends Equatable {
  /// Tels que le fichier du personnel les écrit.
  final Set<String> staff;
  final ManualArrearNature nature;
  final String month;
  final String currency;
  final int amountInCents;
  final String reason;
  final List<CapturedDocument> proofs;

  const PayrollManualArrearForm({
    required this.nature,
    required this.month,
    required this.currency,
    this.staff = const {},
    this.amountInCents = 0,
    this.reason = '',
    this.proofs = const [],
  });

  PayrollManualArrearForm copyWith({
    Set<String>? staff,
    ManualArrearNature? nature,
    String? month,
    String? currency,
    int? amountInCents,
    String? reason,
    List<CapturedDocument>? proofs,
  }) => PayrollManualArrearForm(
    staff: staff ?? this.staff,
    nature: nature ?? this.nature,
    month: month ?? this.month,
    currency: currency ?? this.currency,
    amountInCents: amountInCents ?? this.amountInCents,
    reason: reason ?? this.reason,
    proofs: proofs ?? this.proofs,
  );

  int get totalInCents => amountInCents * staff.length;

  /// Ce qui manque avant l'approbation ; `null` : complet.
  PayrollPaymentRule? blocker(PayrollPaymentSettings settings) {
    if (staff.isEmpty) return PayrollPaymentRule.empty;
    if (amountInCents <= 0) return PayrollPaymentRule.invalid;
    if (nature == ManualArrearNature.other
        ? !PayrollPaymentGestureKind.isReasonValid(reason)
        : reason.trim().length > PayrollPaymentGestureKind.maxReasonLength) {
      return PayrollPaymentRule.reasonRequired;
    }
    return PayrollPaymentChecks.proofsRule(
      proofs,
      required:
          settings.openingBalanceProofRequired &&
          nature == ManualArrearNature.openingBalance,
    );
  }

  ManualArrearDraft get draft => ManualArrearDraft(
    nature: nature,
    originMonth: month,
    currency: currency,
    amountPerStaffInCents: amountInCents,
    staffMemberIds: staff.toList(),
    reason: reason.trim().isEmpty ? null : reason.trim(),
    proofs: proofs,
  );

  @override
  List<Object?> get props => [
    staff,
    nature,
    month,
    currency,
    amountInCents,
    reason,
    proofs,
  ];
}
