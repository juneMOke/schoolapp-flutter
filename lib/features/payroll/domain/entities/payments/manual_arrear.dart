import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_parts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';

/// Une dette créée à la main : une nature, une période, un même montant pour
/// un ou plusieurs agents (contrat Paie v2, §5).
class ManualArrear extends Equatable {
  final String id;

  /// `ARR-AAAAMM-NN`, attribué par le serveur ; `null` avant l'accusé.
  final String? reference;
  final ManualArrearNature nature;

  /// `YYYY-MM`.
  final String originMonth;
  final String currency;
  final int amountPerStaffInCents;
  final List<String> staffMemberIds;
  final String? reason;

  /// L'état du serveur ; `null` : il ne connaît pas encore cet arriéré.
  final ManualArrearStatus? serverStatus;
  final PayrollCircuitKind circuit;
  final PayrollReviewStatus? reviewStatus;
  final bool selfApproved;
  final String? rejectionReason;
  final PayrollPaymentFlag? flag;
  final PayrollPaymentDeclaration? declaration;
  final List<PayrollPaymentProof> proofs;
  final List<PayrollPaymentGesture> gestures;

  /// Les versements vivants, par agent (identifiant en minuscules).
  final Map<String, int> paidByStaff;
  final String clientUpdatedAt;
  final bool isDeleted;
  final RecordSyncState syncState;
  final String? syncError;
  final String? syncErrorCode;

  const ManualArrear({
    required this.id,
    required this.nature,
    required this.originMonth,
    required this.currency,
    required this.amountPerStaffInCents,
    required this.staffMemberIds,
    required this.clientUpdatedAt,
    this.reference,
    this.reason,
    this.serverStatus,
    this.circuit = PayrollCircuitKind.validation,
    this.reviewStatus,
    this.selfApproved = false,
    this.rejectionReason,
    this.flag,
    this.declaration,
    this.proofs = const [],
    this.gestures = const [],
    this.paidByStaff = const {},
    this.isDeleted = false,
    this.syncState = RecordSyncState.synced,
    this.syncError,
    this.syncErrorCode,
  });

  bool get isNumberPending => reference == null;

  bool get isDeclaration => circuit == PayrollCircuitKind.declaration;

  /// L'état à montrer. Un envoi en file se lit « à valider », même déclaré :
  /// il n'est dû, donc payable, qu'une fois accusé par le serveur. `null` :
  /// l'envoi a été refusé, la saisie est à reprendre.
  ManualArrearStatus? get status => switch (syncState) {
    RecordSyncState.pending => ManualArrearStatus.submitted,
    RecordSyncState.failed => serverStatus,
    _ => serverStatus ?? ManualArrearStatus.unknown,
  };

  int paidTo(String staffMemberId) =>
      paidByStaff[staffMemberId.toLowerCase()] ?? 0;

  /// Ce qui reste dû à un agent, jamais négatif.
  int remainingOf(String staffMemberId) {
    final left = amountPerStaffInCents - paidTo(staffMemberId);
    return left < 0 ? 0 : left;
  }

  int get totalInCents => amountPerStaffInCents * staffMemberIds.length;

  int get remainingInCents =>
      staffMemberIds.fold(0, (sum, id) => sum + remainingOf(id));

  PayrollPaymentGesture? get pendingGesture =>
      gestures.where((gesture) => gesture.isInFlight).lastOrNull;

  @override
  List<Object?> get props => [
    id,
    reference,
    nature,
    originMonth,
    currency,
    amountPerStaffInCents,
    staffMemberIds,
    reason,
    serverStatus,
    circuit,
    reviewStatus,
    selfApproved,
    rejectionReason,
    flag,
    declaration,
    proofs,
    gestures,
    paidByStaff,
    clientUpdatedAt,
    isDeleted,
    syncState,
    syncError,
    syncErrorCode,
  ];
}

/// Le versement d'un arriéré créé à la main. Il a la forme d'un versement de
/// salaire, sans mois de paie ni validation.
class ManualArrearDisbursement extends Equatable {
  final String arrearId;

  /// `month` y porte la période d'origine de l'arriéré.
  final PayrollDisbursement disbursement;

  const ManualArrearDisbursement({
    required this.arrearId,
    required this.disbursement,
  });

  @override
  List<Object?> get props => [arrearId, disbursement];
}
