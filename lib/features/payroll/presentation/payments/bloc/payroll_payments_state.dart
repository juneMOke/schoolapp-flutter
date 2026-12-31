import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';

enum PayrollPaymentsLoad { loading, ready, failure }

/// Les trois assistants ouverts depuis Paiements.
enum PayrollAssistant { salaries, arrears, manualArrear }

/// L'assistant demandé par un bouton ou par l'adresse.
class PayrollAssistantRequest extends Equatable {
  final PayrollAssistant kind;

  /// Le mois ou l'agent déjà choisi.
  final String? month;
  final String? staffMemberId;

  /// Le brouillon repris ; `null` : un paiement neuf.
  final String? paymentId;

  const PayrollAssistantRequest(
    this.kind, {
    this.month,
    this.staffMemberId,
    this.paymentId,
  });

  @override
  List<Object?> get props => [kind, month, staffMemberId, paymentId];
}

/// Un versement refusé : l'argent est sorti, le serveur ne l'a pas enregistré.
class PayrollRefusedMoney extends Equatable {
  final PayrollDisbursement disbursement;

  /// `null` : un versement de salaire.
  final ManualArrearDisbursement? manual;

  const PayrollRefusedMoney(this.disbursement, [this.manual]);

  @override
  List<Object?> get props => [disbursement, manual];
}

class PayrollPaymentsState extends Equatable {
  final PayrollPaymentsLoad load;
  final Failure? failure;
  final PayrollSnapshot snapshot;
  final PayrollPaymentBook book;
  final PayrollPaymentsOverview overview;

  /// `YYYY-MM-DD`.
  final String today;
  final PayrollPaymentsQuestion question;

  /// Le paiement ouvert (ou un groupe de l'historique) ; `null` : la liste.
  final String? openId;
  final PayrollAssistantRequest? assistant;

  /// Le livre du mois choisi en période, pour ses documents et sa
  /// réouverture ; `null` : toutes les périodes.
  final PayrollMonthView? monthView;

  /// Le solde de la caisse d'espèces par devise ; absente = inconnu.
  final Map<String, int> cash;

  /// Les paiements dont un geste attend sa réponse.
  final Set<String> sending;

  /// Le paiement qu'un geste vient de changer : sa ligne s'éclaire.
  final String? lit;

  const PayrollPaymentsState({
    required this.load,
    required this.today,
    this.failure,
    this.snapshot = PayrollSnapshot.empty,
    this.book = PayrollPaymentBook.empty,
    this.overview = PayrollPaymentsOverview.empty,
    this.question = const PayrollPaymentsQuestion(),
    this.openId,
    this.assistant,
    this.monthView,
    this.cash = const {},
    this.sending = const {},
    this.lit,
  });

  bool get isReady => load == PayrollPaymentsLoad.ready;

  String get currentMonth => today.substring(0, 7);

  PayrollPaymentLedger get ledger => PayrollPaymentLedger(snapshot, book);

  PayrollPaymentSettings get settings => snapshot.settings.payments;

  PayrollPaymentEntry? get open => overview.entry(openId);

  PayrollPaymentContext contextFor(
    PayrollRights rights, {
    required bool online,
  }) => PayrollPaymentContext(ledger: ledger, rights: rights, online: online);

  String nameOf(String staffMemberId) =>
      snapshot.member(staffMemberId)?.fullName ?? staffMemberId;

  List<PayrollRefusedMoney> get toRegularize => [
    for (final d in snapshot.disbursements)
      if (d.needsRegularization && !d.isCancelled) PayrollRefusedMoney(d),
    for (final m in book.manualDisbursements)
      if (m.disbursement.needsRegularization && !m.disbursement.isCancelled)
        PayrollRefusedMoney(m.disbursement, m),
  ];

  /// Ce qui attend de partir : paiements, gestes et versements.
  int get pendingCount =>
      book.payments
          .where(
            (p) =>
                p.syncState == RecordSyncState.pending ||
                p.pendingGesture != null,
          )
          .length +
      snapshot.disbursements
          .where((d) => d.syncState == RecordSyncState.pending)
          .length +
      book.manualDisbursements
          .where((m) => m.disbursement.syncState == RecordSyncState.pending)
          .length;

  PayrollPaymentsState copyWith({
    PayrollPaymentsLoad? load,
    Failure? Function()? failure,
    PayrollSnapshot? snapshot,
    PayrollPaymentBook? book,
    PayrollPaymentsOverview? overview,
    String? today,
    PayrollPaymentsQuestion? question,
    String? Function()? openId,
    PayrollAssistantRequest? Function()? assistant,
    PayrollMonthView? Function()? monthView,
    Map<String, int>? cash,
    Set<String>? sending,
    String? Function()? lit,
  }) => PayrollPaymentsState(
    load: load ?? this.load,
    failure: failure == null ? this.failure : failure(),
    snapshot: snapshot ?? this.snapshot,
    book: book ?? this.book,
    overview: overview ?? this.overview,
    today: today ?? this.today,
    question: question ?? this.question,
    openId: openId == null ? this.openId : openId(),
    assistant: assistant == null ? this.assistant : assistant(),
    monthView: monthView == null ? this.monthView : monthView(),
    cash: cash ?? this.cash,
    sending: sending ?? this.sending,
    lit: lit == null ? this.lit : lit(),
  );

  @override
  List<Object?> get props => [
    load,
    failure,
    snapshot,
    book,
    overview,
    today,
    question,
    openId,
    assistant,
    monthView,
    cash,
    sending,
    lit,
  ];
}
