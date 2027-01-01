import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_fingerprint.dart';

/// Un geste du fil d'un paiement ou d'un arriéré créé à la main, posé ici ou
/// descendu.
class PayrollPaymentGesture extends Equatable {
  final String id;
  final PayrollPaymentGestureKind kind;

  /// Instant UTC ISO-8601.
  final String at;
  final String? authorId;
  final String? authorName;
  final String? reason;
  final String? flagReasonCode;

  /// L'état ne bouge qu'à l'accusé du serveur.
  final bool needsReceipt;
  final RecordSyncState syncState;
  final String? syncError;
  final String? syncErrorCode;
  final PayrollPaymentRefusalDetails? refusal;

  const PayrollPaymentGesture({
    required this.id,
    required this.kind,
    required this.at,
    this.authorId,
    this.authorName,
    this.reason,
    this.flagReasonCode,
    this.needsReceipt = false,
    this.syncState = RecordSyncState.synced,
    this.syncError,
    this.syncErrorCode,
    this.refusal,
  });

  bool get isInFlight => syncState == RecordSyncState.pending;

  bool get isRefused => syncState == RecordSyncState.failed;

  @override
  List<Object?> get props => [
    id,
    kind,
    at,
    authorId,
    authorName,
    reason,
    flagReasonCode,
    needsReceipt,
    syncState,
    syncError,
    syncErrorCode,
    refusal,
  ];
}

/// Le montant que le serveur trouve pour un élément d'un paiement refusé.
typedef PayrollServerAmount = ({
  String staffMemberId,
  PayrollItemSource? source,
  String? key,
  int? dueInCents,
  int? amountInCents,
  int? availableInCents,
});

/// Ce que le serveur joint à un refus, pour que l'écran compare et nomme les
/// agents (`details`, §8). Tout y est facultatif.
class PayrollPaymentRefusalDetails extends Equatable {
  final List<PayrollServerAmount> lines;

  /// Les agents en cause, ceux des lignes compris.
  final Set<String> staffMemberIds;

  /// Le livre du mois tel que le serveur le calcule (`PAYROLL_STALE`).
  final PayrollFingerprint? ledger;

  /// Le champ fautif (`INVALID_PAYMENT`).
  final String? field;

  /// L'état trouvé par le serveur (`GESTURE_NOT_APPLICABLE`).
  final PayrollPaymentStatus? status;

  /// Le plafond et le cumul (`DECLARATION_LIMIT_EXCEEDED`).
  final int? limitInCents;
  final int? cumulatedInCents;

  const PayrollPaymentRefusalDetails({
    this.lines = const [],
    this.staffMemberIds = const {},
    this.ledger,
    this.field,
    this.status,
    this.limitInCents,
    this.cumulatedInCents,
  });

  @override
  List<Object?> get props => [
    lines,
    staffMemberIds,
    ledger,
    field,
    status,
    limitInCents,
    cumulatedInCents,
  ];
}
