/// Le geste posé sur un versement.
enum PaymentCorrectionGesture {
  /// Le versement n'aurait pas dû exister.
  cancel,

  /// Le versement existe, mais il est faux : il est annulé et remplacé.
  replace,
}

/// Motif d'une correction, en liste fermée (R6). Le code voyage sur le fil ;
/// la précision libre voyage à côté, dans `reason`.
enum PaymentCorrectionReason {
  refunded('REFUNDED', PaymentCorrectionGesture.cancel),
  duplicate('DUPLICATE', PaymentCorrectionGesture.cancel),
  wrongDevice('WRONG_DEVICE', PaymentCorrectionGesture.cancel),
  wrongAmount('WRONG_AMOUNT', PaymentCorrectionGesture.replace),
  wrongAllocation('WRONG_ALLOCATION', PaymentCorrectionGesture.replace),
  wrongStudent('WRONG_STUDENT', PaymentCorrectionGesture.replace),

  /// Erreur de devise (Finances v2, contrat §3.4) : jamais proposée par les
  /// écrans v1.
  wrongCurrency('WRONG_CURRENCY', null, offeredInV1: false),

  /// Valable pour les deux gestes ; la précision devient obligatoire.
  other('OTHER', null);

  const PaymentCorrectionReason(
    this.code,
    this._gesture, {
    this.offeredInV1 = true,
  });

  final String code;
  final PaymentCorrectionGesture? _gesture;

  /// Le motif figure dans les listes par geste des écrans v1.
  final bool offeredInV1;

  /// La **liste unique** des Finances v2 (contrat §3.4), pour annuler comme
  /// pour corriger, dans l'ordre de la spec. Le serveur ne lie aucun motif à
  /// un geste ; `REFUNDED` et `WRONG_DEVICE` restent lisibles, plus proposés.
  static const List<PaymentCorrectionReason> unified = [
    wrongAmount,
    wrongStudent,
    wrongAllocation,
    wrongCurrency,
    duplicate,
    other,
  ];

  /// Le motif a un sens pour ce geste : tout motif de la liste unique vaut
  /// pour les deux gestes ; `REFUNDED` et `WRONG_DEVICE`, hérités, ne valent
  /// que pour une annulation.
  bool fits(PaymentCorrectionGesture gesture) =>
      unified.contains(this) || _gesture == null || _gesture == gesture;

  bool get requiresDetail => this == PaymentCorrectionReason.other;

  /// Les motifs proposés par les écrans v1 pour un geste, dans l'ordre
  /// d'affichage.
  static List<PaymentCorrectionReason> forGesture(
    PaymentCorrectionGesture gesture,
  ) => values
      .where(
        (r) => r.offeredInV1 && (r._gesture == null || r._gesture == gesture),
      )
      .toList(growable: false);

  static PaymentCorrectionReason? fromCode(String? code) {
    for (final reason in values) {
      if (reason.code == code) return reason;
    }
    return null;
  }
}
