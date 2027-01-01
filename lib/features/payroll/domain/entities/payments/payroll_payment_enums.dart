import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

// Les mots du paiement (contrat Paie v2, §1). Chaque enum a une valeur
// `unknown` : une valeur que le serveur introduira plus tard se lit, ne plante
// jamais, et n'autorise aucun geste.

T _read<T extends StaffWired>(List<T> values, String? wire, T unknown) =>
    staffByWire(values, wire) ?? unknown;

/// Ce que paie un paiement : un mois de salaires, ou des arriérés.
enum PayrollPaymentKind implements StaffWired {
  salaries('SALARIES'),
  arrears('ARREARS'),
  unknown('');

  const PayrollPaymentKind(this.wire);
  @override
  final String wire;

  static PayrollPaymentKind fromWire(String? wire) =>
      _read(values, wire, unknown);
}

/// L'état d'un paiement (§1.2).
enum PayrollPaymentStatus implements StaffWired {
  draft('DRAFT'),
  submitted('SUBMITTED'),
  approved('APPROVED'),
  paid('PAID'),
  closed('CLOSED'),
  rejected('REJECTED'),
  cancelled('CANCELLED'),
  unknown('');

  const PayrollPaymentStatus(this.wire);
  @override
  final String wire;

  static PayrollPaymentStatus fromWire(String? wire) =>
      _read(values, wire, unknown);

  /// Retient-il ce qui lui reste à verser ? Un état inconnu retient : mieux
  /// vaut proposer trop peu que payer deux fois.
  bool get reserves => this == submitted || this == approved || this == unknown;

  /// En vigueur : il a décidé de ce qui se verse et de ce qui se diffère
  /// (§3.4).
  bool get isInForce => this == approved || this == paid || this == closed;
}

/// Par où un paiement a été autorisé.
enum PayrollCircuitKind implements StaffWired {
  validation('VALIDATION'),
  declaration('DECLARATION'),
  unknown('');

  const PayrollCircuitKind(this.wire);
  @override
  final String wire;

  /// Absent : le circuit ordinaire.
  static PayrollCircuitKind fromWire(String? wire) =>
      wire == null ? validation : _read(values, wire, unknown);
}

/// Où en est la vérification d'une déclaration.
enum PayrollReviewStatus implements StaffWired {
  toReview('TO_REVIEW'),
  conform('CONFORM'),
  flagged('FLAGGED'),
  unknown('');

  const PayrollReviewStatus(this.wire);
  @override
  final String wire;

  static PayrollReviewStatus? fromWire(String? wire) =>
      wire == null ? null : _read(values, wire, unknown);
}

/// D'où vient un montant à verser : la paie d'un mois, ou un arriéré créé à
/// la main.
enum PayrollItemSource implements StaffWired {
  payroll('PAYROLL'),
  manual('MANUAL'),
  unknown('');

  const PayrollItemSource(this.wire);
  @override
  final String wire;

  static PayrollItemSource fromWire(String? wire) =>
      _read(values, wire, unknown);
}

/// Un geste sur un paiement ou sur un arriéré créé à la main (§1.3, §5).
enum PayrollPaymentGestureKind implements StaffWired {
  submit('SUBMIT'),
  withdraw('WITHDRAW'),
  approve('APPROVE'),
  reject('REJECT'),
  correct('CORRECT'),
  delete('DELETE'),
  close('CLOSE'),
  reviewConform('REVIEW_CONFORM'),
  reviewFlag('REVIEW_FLAG'),
  cancelDeclaration('CANCEL_DECLARATION'),

  /// Déclarer a sa propre route ; sur la tablette, il est un geste comme les
  /// autres, le premier du fil.
  declare('DECLARE'),
  unknown('');

  const PayrollPaymentGestureKind(this.wire);
  @override
  final String wire;

  static PayrollPaymentGestureKind fromWire(String? wire) =>
      _read(values, wire, unknown);

  /// Un motif libre de 4 à 500 caractères.
  bool get needsReason => this == reject || this == close;

  /// Un motif pris dans la liste de l'école.
  bool get needsFlagReason => this == reviewFlag;

  /// Porte l'empreinte des éléments vus (§3.6).
  bool get carriesDigest =>
      this == submit || this == approve || this == declare;

  /// Se confirme sur l'accusé du serveur : tant qu'il n'est pas venu, l'état
  /// affiché ne bouge pas (§1.3, « Réseau oui »). Déclarer dépend du mois.
  bool get needsReceipt => switch (this) {
    submit || correct || delete || declare => false,
    _ => true,
  };

  static const int minReasonLength = 4;
  static const int maxReasonLength = 500;

  static bool isReasonValid(String? reason) {
    final length = reason?.trim().length ?? 0;
    return length >= minReasonLength && length <= maxReasonLength;
  }
}

/// La nature d'un arriéré créé à la main (§5).
enum ManualArrearNature implements StaffWired {
  openingBalance('OPENING_BALANCE'),
  regularization('REGULARIZATION'),
  other('OTHER'),
  unknown('');

  const ManualArrearNature(this.wire);
  @override
  final String wire;

  static ManualArrearNature fromWire(String? wire) =>
      _read(values, wire, unknown);

  /// Les trois natures que l'école peut proposer.
  static const List<ManualArrearNature> selectable = [
    openingBalance,
    regularization,
    other,
  ];
}

/// L'état d'un arriéré créé à la main (§5).
enum ManualArrearStatus implements StaffWired {
  submitted('SUBMITTED'),
  approved('APPROVED'),
  settled('SETTLED'),
  rejected('REJECTED'),
  withdrawn('WITHDRAWN'),
  cancelled('CANCELLED'),
  unknown('');

  const ManualArrearStatus(this.wire);
  @override
  final String wire;

  static ManualArrearStatus fromWire(String? wire) =>
      _read(values, wire, unknown);

  /// Dû aux agents : il se paie.
  bool get isDue => this == approved;
}

/// Dans quel ordre un paiement éteint les arriérés d'un agent (§3.3).
enum PayrollArrearsOrder implements StaffWired {
  oldestFirst('OLDEST_FIRST'),
  priorityFirst('PRIORITY_FIRST');

  const PayrollArrearsOrder(this.wire);
  @override
  final String wire;

  static PayrollArrearsOrder fromWire(String? wire) =>
      staffByWire(values, wire) ?? oldestFirst;
}
