/// Les agrégats d'outbox de la paie, et les clés qui les ordonnent.
///
/// Le moteur n'ordonne rien par agrégat ; les handlers de la paie le font par
/// `OutboxDao.hasOlderPending`, sur l'`aggregateId` posé ici :
/// - le **mois** (`payroll:YYYY-MM`) : éléments variables, saisies de
///   rubriques, taux du mois, gestes, et l'avance
///   qui commence ce mois-là — un geste attend ce qui a été écrit avant lui ;
/// - la **ligne** (`payroll-line:YYYY-MM:<agent>`) : versements et
///   annulations d'un même salaire, dans l'ordre de pose ;
/// - l'**avance** (`advance:<id>`) : son annulation attend son octroi ;
/// - le **paiement** (`payroll-payment:<id>`) : brouillon, gestes,
///   déclaration, versements et preuves, dans l'ordre de pose ;
/// - l'**arriéré créé à la main** (`manual-arrear:<id>`).
abstract final class PayrollOutbox {
  static const String settings = 'PAYROLL_SETTINGS';
  static const String profile = 'STAFF_PAY_PROFILE';
  static const String variables = 'PAYROLL_VARIABLES';
  static const String deductionType = 'PAYROLL_DEDUCTION_TYPE';
  static const String deduction = 'PAYROLL_DEDUCTION';
  static const String payoutPolicy = 'PAYROLL_PAYOUT_POLICY';
  static const String arrearsPriority = 'PAYROLL_ARREARS_PRIORITY';
  static const String gesture = 'PAYROLL_GESTURE';
  static const String advance = 'SALARY_ADVANCE';
  static const String advanceCancellation = 'SALARY_ADVANCE_CANCELLATION';
  static const String disbursement = 'PAYROLL_DISBURSEMENT';
  static const String disbursementCancellation =
      'PAYROLL_DISBURSEMENT_CANCELLATION';

  // Paie v2 : les paiements et les arriérés créés à la main (contrat §4, §5).
  static const String payment = 'PAYROLL_PAYMENT';
  static const String paymentGesture = 'PAYROLL_PAYMENT_GESTURE';
  static const String paymentDeclaration = 'PAYROLL_PAYMENT_DECLARATION';
  static const String paymentProof = 'PAYROLL_PAYMENT_PROOF';
  static const String paymentDisbursement = 'PAYROLL_PAYMENT_DISBURSEMENT';
  static const String manualArrear = 'PAYROLL_MANUAL_ARREAR';
  static const String manualArrearGesture = 'PAYROLL_MANUAL_ARREAR_GESTURE';
  static const String manualArrearDeclaration =
      'PAYROLL_MANUAL_ARREAR_DECLARATION';
  static const String manualArrearProof = 'PAYROLL_MANUAL_ARREAR_PROOF';
  static const String manualDisbursementCancellation =
      'PAYROLL_MANUAL_DISBURSEMENT_CANCELLATION';

  /// Ce qui se pose sur le mois et entre dans le livre qu'un paiement
  /// verrouille : tout cela part avant lui.
  static const Set<String> monthInputs = {
    variables,
    deduction,
    payoutPolicy,
    gesture,
    advance,
  };

  /// Ce qui fait vivre un paiement, preuves à part : elles ne retiennent rien.
  static const Set<String> paymentSteps = {
    payment,
    paymentGesture,
    paymentDeclaration,
    paymentDisbursement,
  };

  /// Ce qui fait vivre un arriéré, preuves ajoutées à part, comme ci-dessus.
  static const Set<String> manualArrearSteps = {
    manualArrear,
    manualArrearGesture,
    manualArrearDeclaration,
  };

  static const Set<String> lineSteps = {disbursement, disbursementCancellation};

  static String entryId(String type, String id) => '$type:$id';

  /// L'entrée d'une saisie « dernier écrit gagne » : **une par saisie**, jamais
  /// repliée. Un id fixe remplacerait l'entrée et la rajeunirait — elle
  /// passerait alors derrière un geste posé entre-temps, qui partirait avec
  /// une empreinte calculée sur une saisie que le serveur n'aurait pas.
  /// Le serveur arbitre les saisies par leur horloge.
  static String saisieId(String type, String key, String clientUpdatedAt) =>
      '$type:$key@$clientUpdatedAt';

  static String monthKey(String month) => 'payroll:$month';

  static String lineKey(String month, String staffMemberId) =>
      'payroll-line:$month:$staffMemberId';

  static String advanceKey(String advanceId) => 'advance:$advanceId';

  static String paymentKey(String paymentId) => 'payroll-payment:$paymentId';

  static String manualArrearKey(String arrearId) => 'manual-arrear:$arrearId';

  static String manualLineKey(String arrearId, String staffMemberId) =>
      'manual-arrear-line:$arrearId:$staffMemberId';

  static String deductionTypeKey(String id) => 'deduction-type:$id';
}
