import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_deduction_codes.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';

/// Une règle de la paie que le geste ne respecte pas — refusée **avant** la
/// file d'envoi, où le même refus serait devenu terminal.
enum PayrollRule {
  /// La paie n'est plus en brouillon (soumise, validée, ou un geste en vol).
  notEditable,

  /// Le geste ne part pas de l'état affiché.
  wrongPhase,
  previousNotValidated,
  attendanceOpen,
  hasDisbursements,

  /// Un paiement soumis ou approuvé touche ce mois : il ne se rouvre pas.
  hasActivePayment,
  reasonRequired,

  /// Un vacataire n'a pas d'heures supplémentaires.
  overtimeNotAllowed,

  /// Jours prestés hors de `[0, diviseur]`, ou saisis pour un vacataire à
  /// l'heure.
  workedDaysOutOfRange,
  invalidAmount,
  invalidInstallments,

  /// L'école a coupé les avances ou les prêts : plus de nouvelle demande. Ce
  /// qui court, ou ce qui est déjà approuvé, va jusqu'au bout.
  advanceKindDisabled,

  /// Le mois de départ d'une avance est déjà soumis ou validé.
  monthLocked,

  /// L'agent n'a pas de contrat qui le paie.
  noContract,

  /// Une retenue de cette avance est déjà figée.
  alreadyDeducted,

  /// L'avance est née d'une dépense : elle se gère dans les Dépenses (B5).
  followsExpense,

  /// Le type « Avance au personnel » n'est pas encore semé (T12).
  advanceTypeMissing,
  notValidated,
  nothingToDisburse,
  alreadyDisbursed,

  /// Le versement dépasse ce qui reste dû sur ce salaire (B3, T7).
  exceedsBalance,
  signatureRequired,
  mobileDetailsRequired,
  invalidReference,
  bankDetailsRequired,

  /// Un mois plus récent est déjà soumis ou validé.
  laterPayrollLocked,

  /// Hors de la période de paie de l'école.
  monthOutOfRange,

  /// Une saisie que le serveur juge invalide.
  invalidData,
  alreadyCancelled,

  /// Le compte n'a pas le droit du geste (403).
  forbidden,

  /// La fiche de l'agent a été refusée : ce qui en dépend échoue avec elle.
  parentRefused,

  /// Les chiffres du serveur diffèrent de ceux vus (`PAYROLL_STALE`).
  stale,

  /// La rubrique a déjà été saisie ou figée : elle s'archive.
  deductionTypeInUse,
  deductionTypeLabelTaken,
  deductionTypeLimitReached,

  /// Ce code est déjà pris dans l'école, archivées comprises.
  deductionTypeCodeTaken,

  /// Le code et la devise d'une rubrique utilisée ne changent plus.
  deductionTypeFieldLocked,

  /// La devise n'est pas réglée par l'école.
  deductionTypeCurrencyUnknown,

  /// La rubrique est archivée : seule la mise à 0 passe.
  deductionTypeArchived,

  /// La saisie est dans une autre devise que la ligne du mois.
  deductionCurrencyMismatch,

  /// La rubrique visée a été supprimée, ou refusée.
  deductionTypeGone,

  /// Une saisie vise une rubrique que la tablette ne connaît pas encore.
  deductionTypeUnknown,

  /// Une modification de rubrique a été refusée : à corriger avant de soumettre.
  deductionTypeRefused,
}

class PayrollRuleFailure extends ValidationFailure {
  final PayrollRule rule;

  PayrollRuleFailure(this.rule) : super('Paie : ${rule.name}');

  @override
  List<Object?> get props => [...super.props, rule];
}

/// La règle que dit un blocage du livre.
extension PayrollBlockerRule on PayrollBlocker {
  PayrollRule get rule => switch (this) {
    PayrollBlocker.previousNotValidated => PayrollRule.previousNotValidated,
    PayrollBlocker.attendanceOpen => PayrollRule.attendanceOpen,
    PayrollBlocker.hasDisbursements => PayrollRule.hasDisbursements,
    PayrollBlocker.hasActivePayment => PayrollRule.hasActivePayment,
    PayrollBlocker.deductionCurrency => PayrollRule.deductionCurrencyMismatch,
    PayrollBlocker.deductionTypeUnknown => PayrollRule.deductionTypeUnknown,
    PayrollBlocker.deductionTypeRefused => PayrollRule.deductionTypeRefused,
  };
}

/// La règle que dit un refus du serveur, quand elle a son libellé ; `null`
/// pour un code inconnu (il s'affiche alors tel quel).
PayrollRule? payrollRuleOfServerCode(String? code) => switch (code) {
  'PREVIOUS_PAYROLL_NOT_VALIDATED' => PayrollRule.previousNotValidated,
  'ATTENDANCE_MONTH_NOT_CLOSED' => PayrollRule.attendanceOpen,
  'PAYROLL_HAS_DISBURSEMENTS' => PayrollRule.hasDisbursements,
  'PAYROLL_HAS_ACTIVE_PAYMENT' => PayrollRule.hasActivePayment,
  'GESTURE_NOT_APPLICABLE' => PayrollRule.wrongPhase,
  'REASON_REQUIRED' => PayrollRule.reasonRequired,
  'PAYROLL_NOT_DRAFT' => PayrollRule.notEditable,
  'OVERTIME_NOT_ALLOWED' => PayrollRule.overtimeNotAllowed,
  'INVALID_DAYS_WORKED' => PayrollRule.workedDaysOutOfRange,
  'STAFF_NOT_ON_PAYROLL' => PayrollRule.noContract,
  'ADVANCE_MONTH_LOCKED' => PayrollRule.monthLocked,
  'ADVANCE_KIND_DISABLED' => PayrollRule.advanceKindDisabled,
  'ADVANCE_CURRENCY_MISMATCH' ||
  'DISBURSEMENT_CURRENCY_MISMATCH' ||
  'AMOUNT_MISMATCH' => PayrollRule.invalidAmount,
  'ADVANCE_ALREADY_DEDUCTED' => PayrollRule.alreadyDeducted,
  'ADVANCE_FROM_EXPENSE' => PayrollRule.followsExpense,
  'ALREADY_DISBURSED' => PayrollRule.alreadyDisbursed,
  'DISBURSEMENT_EXCEEDS_BALANCE' => PayrollRule.exceedsBalance,
  'NOTHING_TO_DISBURSE' => PayrollRule.nothingToDisburse,
  'SIGNATURE_REQUIRED' => PayrollRule.signatureRequired,
  'PAYROLL_NOT_VALIDATED' => PayrollRule.notValidated,
  'LATER_PAYROLL_LOCKED' => PayrollRule.laterPayrollLocked,
  'PAYROLL_MONTH_OUT_OF_RANGE' => PayrollRule.monthOutOfRange,
  'ALREADY_CANCELLED' => PayrollRule.alreadyCancelled,
  'PAYROLL_GESTURE_FORBIDDEN' || 'HTTP_403' => PayrollRule.forbidden,
  'PAYROLL_STALE' => PayrollRule.stale,
  'STAFF_MEMBER_REFUSED' => PayrollRule.parentRefused,
  'FINGERPRINT_REQUIRED' ||
  'INVALID_ADVANCE' ||
  'INVALID_DISBURSEMENT' ||
  'INVALID_PAY_PROFILE' ||
  'INVALID_PAYROLL_SETTINGS' ||
  'INVALID_PAYOUT' ||
  PayrollDeductionCodes.invalidType => PayrollRule.invalidData,
  PayrollDeductionCodes.inUse => PayrollRule.deductionTypeInUse,
  PayrollDeductionCodes.labelTaken => PayrollRule.deductionTypeLabelTaken,
  PayrollDeductionCodes.limitReached => PayrollRule.deductionTypeLimitReached,
  PayrollDeductionCodes.codeTaken => PayrollRule.deductionTypeCodeTaken,
  PayrollDeductionCodes.fieldLocked => PayrollRule.deductionTypeFieldLocked,
  PayrollDeductionCodes.currencyUnknown =>
    PayrollRule.deductionTypeCurrencyUnknown,
  PayrollDeductionCodes.archived => PayrollRule.deductionTypeArchived,
  PayrollDeductionCodes.currencyMismatch =>
    PayrollRule.deductionCurrencyMismatch,
  PayrollDeductionCodes.tombstoned ||
  PayrollDeductionCodes.typeRefused => PayrollRule.deductionTypeGone,
  final code? when code.endsWith('_ID_CONFLICT') => PayrollRule.invalidData,
  _ => null,
};
