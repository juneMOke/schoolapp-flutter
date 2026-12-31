/// Ce qu'un refus du serveur fait sur la tablette (contrat Paie v2, §8).
enum PayrollRefusalEffect {
  /// Un prérequis n'est pas arrivé : l'envoi attend, sans tentative.
  wait,

  /// Le paiement redevient modifiable.
  draft,

  /// Comme [draft], avec les chiffres du serveur à comparer.
  draftWithComparison,

  /// L'état a changé ailleurs : relire le paiement.
  reload,

  /// La fenêtre se rouvre, la saisie est gardée.
  reopenForm,

  /// Le geste est défait, rien d'autre ne bouge.
  cancelGesture,

  /// Brouillon ; et ce qui était déjà remis reste à régulariser.
  draftOrRegularize,

  /// Le paiement reste, la preuve est retirée.
  dropProof,

  /// L'argent est sorti : rien n'est effacé.
  regularize,

  /// Les réglages ont changé ailleurs : relire, ne pas rejouer.
  reloadSettings,

  /// Même identifiant, autre contenu : anomalie à signaler.
  anomaly,
}

/// Les codes de refus de la Paie v2 et leur effet.
abstract final class PayrollPaymentRefusal {
  static const String paymentNotYetSynced = 'PAYROLL_PAYMENT_NOT_YET_SYNCED';
  static const String manualArrearNotYetSynced = 'MANUAL_ARREAR_NOT_YET_SYNCED';
  static const String paymentStale = 'PAYMENT_STALE';
  static const String gestureNotApplicable = 'GESTURE_NOT_APPLICABLE';
  static const String proofLocked = 'PROOF_LOCKED';
  static const String proofUnsupportedType = 'PROOF_UNSUPPORTED_TYPE';
  static const String documentTooLarge = 'DOCUMENT_TOO_LARGE';
  static const String settingsChanged = 'SETTINGS_CHANGED';
  static const String idConflict = 'PAYROLL_PAYMENT_ID_CONFLICT';
  static const String paymentRequired = 'PAYMENT_REQUIRED';

  /// Refus posé par la tablette : le brouillon ou la déclaration dont le geste
  /// ou le versement dépend a lui-même été refusé.
  static const String parentRefused = 'PAYMENT_PARENT_REFUSED';

  static const Map<String, PayrollRefusalEffect> effects = {
    paymentNotYetSynced: PayrollRefusalEffect.wait,
    manualArrearNotYetSynced: PayrollRefusalEffect.wait,
    'PAYROLL_NOT_YET_VALIDATED': PayrollRefusalEffect.wait,
    paymentStale: PayrollRefusalEffect.draftWithComparison,
    'PAYROLL_STALE': PayrollRefusalEffect.draftWithComparison,
    'PAYMENT_EXCEEDS_AVAILABLE': PayrollRefusalEffect.draft,
    'PAYMENT_EMPTY': PayrollRefusalEffect.draft,
    'INVALID_PAYMENT': PayrollRefusalEffect.draft,
    'ATTENDANCE_MONTH_NOT_CLOSED': PayrollRefusalEffect.draft,
    'PREVIOUS_PAYROLL_NOT_VALIDATED': PayrollRefusalEffect.draft,
    'LATER_PAYROLL_LOCKED': PayrollRefusalEffect.draft,
    'DEDUCTION_CURRENCY_MISMATCH': PayrollRefusalEffect.draft,
    gestureNotApplicable: PayrollRefusalEffect.reload,
    'REASON_REQUIRED': PayrollRefusalEffect.reopenForm,
    'PAYMENT_GESTURE_FORBIDDEN': PayrollRefusalEffect.cancelGesture,
    'DECLARATION_DISABLED': PayrollRefusalEffect.draftOrRegularize,
    'DECLARATION_LIMIT_EXCEEDED': PayrollRefusalEffect.draftOrRegularize,
    'DECLARATION_PROOF_REQUIRED': PayrollRefusalEffect.draftOrRegularize,
    proofLocked: PayrollRefusalEffect.dropProof,
    proofUnsupportedType: PayrollRefusalEffect.dropProof,
    documentTooLarge: PayrollRefusalEffect.dropProof,
    'PAYMENT_NOT_PAYABLE': PayrollRefusalEffect.regularize,
    'STAFF_NOT_ON_PAYMENT': PayrollRefusalEffect.regularize,
    'DISBURSEMENT_EXCEEDS_BALANCE': PayrollRefusalEffect.regularize,
    'PAYROLL_REOPENED_SINCE': PayrollRefusalEffect.regularize,
    'SIGNATURE_REQUIRED': PayrollRefusalEffect.regularize,
    'INVALID_DISBURSEMENT': PayrollRefusalEffect.regularize,
    paymentRequired: PayrollRefusalEffect.regularize,
    'PAYROLL_HAS_ACTIVE_PAYMENT': PayrollRefusalEffect.cancelGesture,
    'MANUAL_ARREAR_IN_USE': PayrollRefusalEffect.cancelGesture,
    'INVALID_MANUAL_ARREAR': PayrollRefusalEffect.reopenForm,
    settingsChanged: PayrollRefusalEffect.reloadSettings,
    idConflict: PayrollRefusalEffect.anomaly,
  };

  /// `null` pour un code inconnu : le refus s'affiche tel quel, et ce qui
  /// porte de l'argent reste à régulariser.
  static PayrollRefusalEffect? effectOf(String? code) => effects[code];
}
