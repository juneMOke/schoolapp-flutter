import 'package:school_app_flutter/core/error/failures.dart';

/// Une règle des paiements que la saisie ne respecte pas — refusée **avant**
/// la file d'envoi, où le même refus serait devenu terminal. Les libellés
/// appartiennent aux écrans.
enum PayrollPaymentRule {
  /// L'état du paiement ne permet pas ce geste.
  notApplicable,
  forbidden,

  /// Un geste attend encore son accusé.
  busy,
  offline,

  /// Aucun agent, ou un total à 0.
  empty,
  invalid,

  /// Le dû a changé depuis la préparation : les montants sont à revoir.
  stale,

  /// Déjà versé ou réservé ailleurs ; les agents sont nommés.
  exceedsAvailable,
  attendanceOpen,
  previousNotValidated,
  laterPayrollLocked,
  reasonRequired,
  flagReasonRequired,
  declarationDisabled,

  /// Le cumul des déclarations pas encore jugées conformes dépasse le plafond.
  declarationLimitExceeded,
  proofRequired,
  tooManyProofs,
  proofUnsupported,
  proofTooLarge,
  approvalMethodUnknown,

  /// Le mois n'est pas verrouillé sur cette tablette.
  notValidated,
  signatureRequired,
  mobileDetailsRequired,
  bankDetailsRequired,
  invalidReference,
  exceedsBalance,

  /// De l'argent déjà remis et refusé par le serveur ne correspond pas à cette
  /// saisie : il se régularise d'abord.
  refusedMoney,

  /// Un paiement verse ou réserve cet arriéré.
  arrearInUse,

  /// Les réglages ont changé ailleurs : relire, puis refaire la saisie.
  settingsChanged,
}

class PayrollPaymentRuleFailure extends ValidationFailure {
  final PayrollPaymentRule rule;

  /// Les agents en cause, en minuscules.
  final Set<String> staffMemberIds;

  PayrollPaymentRuleFailure(this.rule, {this.staffMemberIds = const {}})
    : super('Paiement : ${rule.name}');

  @override
  List<Object?> get props => [...super.props, rule, staffMemberIds];
}
