import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';

/// Ce qu'une ligne doit à une origine : la paie d'un mois, ou un arriéré créé
/// à la main.
class PayrollPaymentItem extends Equatable {
  final PayrollItemSource source;

  /// Le mois `YYYY-MM`, ou l'identifiant de l'arriéré créé à la main.
  final String key;
  final int dueInCents;
  final int amountInCents;

  /// Déjà versé **par ce paiement**, et ce qu'il lui reste à verser.
  final int paidInCents;
  final int remainingInCents;

  const PayrollPaymentItem({
    required this.source,
    required this.key,
    required this.dueInCents,
    required this.amountInCents,
    this.paidInCents = 0,
    int? remainingInCents,
  }) : remainingInCents = remainingInCents ?? amountInCents - paidInCents;

  PayrollPaymentItem withProgress({
    required int paid,
    required int remaining,
  }) => PayrollPaymentItem(
    source: source,
    key: key,
    dueInCents: dueInCents,
    amountInCents: amountInCents,
    paidInCents: paid,
    remainingInCents: remaining,
  );

  @override
  List<Object?> get props => [
    source,
    key,
    dueInCents,
    amountInCents,
    paidInCents,
    remainingInCents,
  ];
}

/// Un agent d'un paiement ; une ligne de salaires n'a qu'un élément.
class PayrollPaymentLine extends Equatable {
  final String staffMemberId;

  /// Montant saisi à la main, hors de la part et de l'arrondi.
  final bool adjusted;
  final PayoutMode? plannedMode;
  final List<PayrollPaymentItem> items;

  const PayrollPaymentLine({
    required this.staffMemberId,
    required this.items,
    this.adjusted = false,
    this.plannedMode,
  });

  int get dueInCents => items.fold(0, (sum, item) => sum + item.dueInCents);

  int get amountInCents =>
      items.fold(0, (sum, item) => sum + item.amountInCents);

  int get paidInCents => items.fold(0, (sum, item) => sum + item.paidInCents);

  int get remainingInCents =>
      items.fold(0, (sum, item) => sum + item.remainingInCents);

  bool get isSettled => remainingInCents <= 0;

  PayrollPaymentLine withItems(List<PayrollPaymentItem> items) =>
      PayrollPaymentLine(
        staffMemberId: staffMemberId,
        items: items,
        adjusted: adjusted,
        plannedMode: plannedMode,
      );

  @override
  List<Object?> get props => [staffMemberId, adjusted, plannedMode, items];
}

/// Le signalement d'une déclaration par la direction.
class PayrollPaymentFlag extends Equatable {
  final String code;

  /// Le libellé figé au signalement ; il survit à l'archivage du motif.
  final String? label;
  final String? note;

  const PayrollPaymentFlag({required this.code, this.label, this.note});

  @override
  List<Object?> get props => [code, label, note];
}

/// Ce que l'économe a dit de l'accord reçu.
class PayrollPaymentDeclaration extends Equatable {
  final String approvalMethodCode;
  final String? approvalMethodLabel;
  final String? note;

  /// Les agents avaient déjà reçu leur argent.
  final bool alreadyPaid;

  const PayrollPaymentDeclaration({
    required this.approvalMethodCode,
    this.approvalMethodLabel,
    this.note,
    this.alreadyPaid = false,
  });

  static const int maxNoteLength = 500;

  @override
  List<Object?> get props => [
    approvalMethodCode,
    approvalMethodLabel,
    note,
    alreadyPaid,
  ];
}

/// Une preuve d'accord : ses métadonnées. Les octets vivent dans le magasin
/// chiffré, ou se téléchargent à la demande.
class PayrollPaymentProof extends Equatable {
  final String id;
  final String? fileName;
  final String contentType;
  final int sizeBytes;
  final String? addedAt;
  final RecordSyncState syncState;
  final String? syncErrorCode;

  const PayrollPaymentProof({
    required this.id,
    required this.contentType,
    required this.sizeBytes,
    this.fileName,
    this.addedAt,
    this.syncState = RecordSyncState.synced,
    this.syncErrorCode,
  });

  static const int maxPerPayment = 5;

  bool get isRefused => syncState == RecordSyncState.failed;

  @override
  List<Object?> get props => [
    id,
    fileName,
    contentType,
    sizeBytes,
    addedAt,
    syncState,
    syncErrorCode,
  ];
}
