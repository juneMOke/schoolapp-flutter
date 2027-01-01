import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_gesture.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_parts.dart';

export 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
export 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_gesture.dart';
export 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_parts.dart';

/// Un paiement : ce que l'école décide de verser, à des agents, dans une
/// devise (contrat Paie v2, §1.1).
class PayrollPayment extends Equatable {
  final String id;

  /// `PAI-AAAAMM-NN`, attribué par le serveur. `null` avant l'accusé : l'écran
  /// dit alors « n° à venir » ([isNumberPending]).
  final String? reference;
  final PayrollPaymentKind kind;
  final PayrollCircuitKind circuit;

  /// L'état tel que le serveur l'a donné ; `DRAFT` s'il ne connaît pas encore
  /// ce paiement.
  final PayrollPaymentStatus serverStatus;

  /// L'état à montrer : celui du serveur, avancé par les gestes de la tablette
  /// qui n'attendent pas d'accusé.
  final PayrollPaymentStatus status;
  final PayrollReviewStatus? reviewStatus;

  /// `YYYY-MM`, salaires seulement.
  final String? month;
  final String currency;
  final int? trancheRank;
  final int sharePercent;
  final int roundingStepInCents;
  final List<PayrollPaymentLine> lines;
  final bool selfApproved;
  final String? rejectionReason;
  final String? closeReason;
  final PayrollPaymentFlag? flag;
  final PayrollPaymentDeclaration? declaration;
  final List<PayrollPaymentProof> proofs;

  /// Le fil des gestes, dans l'ordre, ceux de la tablette compris.
  final List<PayrollPaymentGesture> gestures;
  final String clientUpdatedAt;

  /// Supprimé au serveur, ou suppression posée sur la tablette.
  final bool isDeleted;

  /// L'envoi du contenu (brouillon ou déclaration), pas celui des gestes.
  final RecordSyncState syncState;
  final String? syncError;
  final String? syncErrorCode;

  const PayrollPayment({
    required this.id,
    required this.kind,
    required this.currency,
    required this.sharePercent,
    required this.roundingStepInCents,
    required this.lines,
    required this.clientUpdatedAt,
    this.reference,
    this.circuit = PayrollCircuitKind.validation,
    this.serverStatus = PayrollPaymentStatus.draft,
    this.status = PayrollPaymentStatus.draft,
    this.reviewStatus,
    this.month,
    this.trancheRank,
    this.selfApproved = false,
    this.rejectionReason,
    this.closeReason,
    this.flag,
    this.declaration,
    this.proofs = const [],
    this.gestures = const [],
    this.isDeleted = false,
    this.syncState = RecordSyncState.synced,
    this.syncError,
    this.syncErrorCode,
  });

  bool get isNumberPending => reference == null;

  bool get isDeclaration => circuit == PayrollCircuitKind.declaration;

  int get dueInCents => lines.fold(0, (sum, line) => sum + line.dueInCents);

  int get amountInCents =>
      lines.fold(0, (sum, line) => sum + line.amountInCents);

  int get paidInCents => lines.fold(0, (sum, line) => sum + line.paidInCents);

  int get remainingInCents =>
      lines.fold(0, (sum, line) => sum + line.remainingInCents);

  /// Les agents entièrement versés, pour « 5 sur 12 ».
  int get paidStaffCount => lines.where((line) => line.isSettled).length;

  PayrollPaymentLine? line(String staffMemberId) {
    final wanted = staffMemberId.toLowerCase();
    for (final line in lines) {
      if (line.staffMemberId.toLowerCase() == wanted) return line;
    }
    return null;
  }

  /// Les mois de paie touchés, du plus ancien au plus récent.
  List<String> get months => {
    ?month,
    for (final line in lines)
      for (final item in line.items)
        if (item.source == PayrollItemSource.payroll) item.key,
  }.toList()..sort();

  Set<String> get manualArrearIds => {
    for (final line in lines)
      for (final item in line.items)
        if (item.source == PayrollItemSource.manual) item.key,
  };

  /// Le geste posé ici et pas encore accusé.
  PayrollPaymentGesture? get pendingGesture =>
      gestures.where((gesture) => gesture.isInFlight).lastOrNull;

  /// Le dernier geste refusé, s'il n'a pas été suivi d'un autre.
  PayrollPaymentGesture? get lastRefusal {
    final last = gestures.lastOrNull;
    return last != null && last.isRefused ? last : null;
  }

  @override
  List<Object?> get props => [
    id,
    reference,
    kind,
    circuit,
    serverStatus,
    status,
    reviewStatus,
    month,
    currency,
    trancheRank,
    sharePercent,
    roundingStepInCents,
    lines,
    selfApproved,
    rejectionReason,
    closeReason,
    flag,
    declaration,
    proofs,
    gestures,
    clientUpdatedAt,
    isDeleted,
    syncState,
    syncError,
    syncErrorCode,
  ];
}
