import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_fingerprint.dart';

/// Ce qu'un paiement en préparation porte. [id] `null` : un paiement neuf.
class PayrollPaymentDraft {
  final String? id;
  final PayrollPaymentKind kind;

  /// `YYYY-MM`, salaires seulement.
  final String? month;
  final String currency;
  final int sharePercent;
  final int roundingStepInCents;
  final List<PayrollPaymentLine> lines;

  const PayrollPaymentDraft({
    required this.kind,
    required this.currency,
    required this.lines,
    this.id,
    this.month,
    this.sharePercent = 100,
    this.roundingStepInCents = 1,
  });

  /// Les mêmes choix, repris d'un paiement existant.
  factory PayrollPaymentDraft.of(PayrollPayment payment) => PayrollPaymentDraft(
    id: payment.id,
    kind: payment.kind,
    month: payment.month,
    currency: payment.currency,
    sharePercent: payment.sharePercent,
    roundingStepInCents: payment.roundingStepInCents,
    lines: payment.lines,
  );
}

/// Comment l'argent a été remis, et sa preuve.
class PayrollPayout {
  final PayoutMode mode;
  final MobileMoneyOperator? operator;
  final String? payoutPhone;
  final String? reference;
  final String? bankName;
  final String? bankAccount;
  final bool signedRegister;

  /// L'envoi groupé ; jamais en espèces.
  final String? batchId;

  /// Instant UTC ISO-8601 ; `null` : maintenant.
  final String? paidAt;

  const PayrollPayout({
    required this.mode,
    this.operator,
    this.payoutPhone,
    this.reference,
    this.bankName,
    this.bankAccount,
    this.signedRegister = false,
    this.batchId,
    this.paidAt,
  });
}

/// Une déclaration : l'accord reçu hors de l'application, ses preuves, et
/// l'argent s'il est déjà remis.
class PayrollDeclarationInput {
  final String approvalMethodCode;
  final String? approvalMethodLabel;
  final String? note;
  final List<CapturedDocument> proofs;

  /// Par agent (identifiant en minuscules), comment il a été payé ; `null` :
  /// rien n'est encore versé.
  final Map<String, PayrollPayout>? alreadyPaid;

  const PayrollDeclarationInput({
    required this.approvalMethodCode,
    this.approvalMethodLabel,
    this.note,
    this.proofs = const [],
    this.alreadyPaid,
  });
}

/// Un geste à poser sur un paiement ou un arriéré créé à la main.
class PayrollGestureInput {
  final PayrollPaymentGestureKind kind;
  final String? reason;
  final String? flagReasonCode;

  /// Les deux empreintes de ce qui a été vu (§3.6).
  final String? linesDigest;
  final PayrollFingerprint? payrollExpected;

  /// Le `clientUpdatedAt` de l'arriéré affiché, tel que reçu : on n'approuve
  /// que ce qu'on a vu (contrat §5).
  final String? expectedClientUpdatedAt;

  const PayrollGestureInput(
    this.kind, {
    this.reason,
    this.flagReasonCode,
    this.linesDigest,
    this.payrollExpected,
    this.expectedClientUpdatedAt,
  });
}

/// Le versement d'un paiement à un agent. [validationGestureIds] : la
/// validation de chaque mois de paie payé.
class PayrollPaymentPayoutDraft {
  final String paymentId;
  final String staffMemberId;
  final List<PayrollPaymentItem> items;

  /// Ce que l'on verse sur chaque élément, dans l'ordre de [items].
  final List<int> amounts;
  final PayrollPayout payout;
  final Map<String, String> validationGestureIds;

  const PayrollPaymentPayoutDraft({
    required this.paymentId,
    required this.staffMemberId,
    required this.items,
    required this.amounts,
    required this.payout,
    required this.validationGestureIds,
  });
}

/// La saisie d'un arriéré créé à la main. [id] `null` : un arriéré neuf.
class ManualArrearDraft {
  final String? id;
  final ManualArrearNature nature;

  /// `YYYY-MM`.
  final String originMonth;
  final String currency;
  final int amountPerStaffInCents;
  final List<String> staffMemberIds;
  final String? reason;
  final List<CapturedDocument> proofs;

  const ManualArrearDraft({
    required this.nature,
    required this.originMonth,
    required this.currency,
    required this.amountPerStaffInCents,
    required this.staffMemberIds,
    this.id,
    this.reason,
    this.proofs = const [],
  });
}
