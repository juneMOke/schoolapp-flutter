import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';

/// L'état d'une marque « à renvoyer », **calculé à chaque lecture et jamais
/// rangé** (Recouvrement v3, § 2.1). Testé dans cet ordre.
enum RecoveryMarkState {
  /// Une levée manuelle existe.
  liftedManual('LIFTED_MANUAL'),

  /// L'élève est en ordre sous la question de la marque.
  liftedSettled('LIFTED_SETTLED'),

  /// Une promesse de paiement est en vigueur.
  suspendedPromise('SUSPENDED_PROMISE'),

  active('ACTIVE');

  final String wire;

  const RecoveryMarkState(this.wire);

  /// La marque compte encore : l'élève est à renvoyer, ou le sera si sa
  /// promesse n'est pas tenue.
  bool get standing => this == active || this == suspendedPromise;

  static RecoveryMarkState? fromWire(String? value) {
    for (final s in values) {
      if (s.wire == value) return s;
    }
    return null;
  }
}

/// L'effet d'une promesse vivante, sous la règle de la lecture (§ 2.2).
enum PaymentPromiseState {
  /// L'élève est en ordre, quelle que soit la date.
  kept('KEPT'),

  /// Aujourd'hui ≤ la date promise.
  inForce('IN_FORCE'),

  /// La date est passée et l'élève n'est pas en ordre.
  broken('BROKEN');

  final String wire;

  const PaymentPromiseState(this.wire);

  static PaymentPromiseState? fromWire(String? value) {
    for (final s in values) {
      if (s.wire == value) return s;
    }
    return null;
  }
}

/// La question que la marque **fige** : ses frais, sa règle, son seuil —
/// jamais une référence à un réglage qui pourrait bouger.
class RecoveryMarkQuestion extends Equatable {
  final List<String> feeCodes;
  final RecoveryRuleKind rule;

  /// Sous [RecoveryRuleKind.atLeast] seulement, dans la devise des frais.
  final Money? threshold;

  const RecoveryMarkQuestion({
    required this.feeCodes,
    required this.rule,
    this.threshold,
  });

  @override
  List<Object?> get props => [feeCodes, rule, threshold];
}

/// Une marque « à renvoyer » : une par (élève, année), même id sur tous les
/// postes ([RecoveryMarkIds]).
class RecoveryMark extends Equatable {
  final String id;
  final String studentId;
  final String academicYearId;

  /// `null` pour une ligne née d'une levée arrivée avant sa marque.
  final RecoveryMarkQuestion? question;
  final DateTime? markedAt;
  final String? markedBy;
  final DateTime? liftedAt;
  final String? liftedBy;
  final String? liftReason;

  /// L'horloge du dernier geste : le dernier écrit gagne.
  final DateTime recordedAt;
  final RecordSyncState syncState;

  const RecoveryMark({
    required this.id,
    required this.studentId,
    required this.academicYearId,
    this.question,
    this.markedAt,
    this.markedBy,
    this.liftedAt,
    this.liftedBy,
    this.liftReason,
    required this.recordedAt,
    this.syncState = RecordSyncState.synced,
  });

  bool get lifted => liftedAt != null;

  @override
  List<Object?> get props => [
    id,
    studentId,
    academicYearId,
    question,
    markedAt,
    markedBy,
    liftedAt,
    liftedBy,
    liftReason,
    recordedAt,
    syncState,
  ];
}

/// Une promesse de paiement. Au plus **une vivante** (non annulée) par
/// (élève, année) ; l'annulation est tracée, jamais effacée.
class PaymentPromise extends Equatable {
  final String id;
  final String studentId;
  final String academicYearId;

  /// Le jour promis ; `null` pour une promesse née d'une annulation arrivée
  /// avant elle.
  final DateTime? promisedFor;
  final Money? amount;
  final String? note;
  final DateTime recordedAt;
  final String? recordedBy;
  final DateTime? cancelledAt;
  final String? cancelledBy;

  /// `SUPERSEDED` : annulée par le serveur au profit d'une plus récente.
  final String? cancelReason;
  final RecordSyncState syncState;

  const PaymentPromise({
    required this.id,
    required this.studentId,
    required this.academicYearId,
    this.promisedFor,
    this.amount,
    this.note,
    required this.recordedAt,
    this.recordedBy,
    this.cancelledAt,
    this.cancelledBy,
    this.cancelReason,
    this.syncState = RecordSyncState.synced,
  });

  static const String supersededReason = 'SUPERSEDED';

  bool get cancelled => cancelledAt != null;

  /// Non annulée, et datée.
  bool get live => !cancelled && promisedFor != null;

  @override
  List<Object?> get props => [
    id,
    studentId,
    academicYearId,
    promisedFor,
    amount,
    note,
    recordedAt,
    recordedBy,
    cancelledAt,
    cancelledBy,
    cancelReason,
    syncState,
  ];
}
