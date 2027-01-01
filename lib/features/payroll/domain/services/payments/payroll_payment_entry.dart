import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_history.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';

/// Une ligne d'un paiement, telle que l'écran la montre.
class PayrollEntryLine extends Equatable {
  final String staffMemberId;
  final int dueInCents;

  /// Ce que le paiement a décidé de verser.
  final int amountInCents;
  final int paidInCents;
  final int remainingInCents;
  final PayrollPaymentLine? line;

  /// Les versements vivants, dans l'ordre où l'argent est sorti.
  final List<PayrollDisbursement> disbursements;

  const PayrollEntryLine({
    required this.staffMemberId,
    required this.dueInCents,
    required this.amountInCents,
    required this.paidInCents,
    required this.remainingInCents,
    this.line,
    this.disbursements = const [],
  });

  /// La part du dû qui n'entre pas dans ce paiement : elle reste due.
  int get leftoverInCents =>
      dueInCents > amountInCents ? dueInCents - amountInCents : 0;

  /// En pour cent entiers du dû.
  int get sharePercent => dueInCents <= 0
      ? 100
      : (amountInCents * 100 / dueInCents).round().clamp(0, 100);

  bool get isPaid => paidInCents > 0 && remainingInCents <= 0;

  @override
  List<Object?> get props => [
    staffMemberId,
    dueInCents,
    amountInCents,
    paidInCents,
    remainingInCents,
    line,
    disbursements,
  ];
}

/// Une ligne de l'écran Paiements : un paiement du circuit, ou des versements
/// faits sans lui (historique : ni numéro, ni circuit — contrat §3.5).
class PayrollPaymentEntry extends Equatable {
  final PayrollPayment? payment;
  final PayrollHistoryGroup? history;

  /// `YYYY-MM-DD`, à Kinshasa : le dernier versement, sinon la préparation.
  final String day;

  /// 1, 2, 3… parmi les paiements de salaires du même mois et de la même
  /// devise ; `null` tant que rien n'est décidé.
  final int? trancheRank;
  final List<PayrollEntryLine> lines;

  const PayrollPaymentEntry({
    required this.day,
    required this.lines,
    this.payment,
    this.history,
    this.trancheRank,
  });

  factory PayrollPaymentEntry.of(
    PayrollPayment payment,
    PayrollPaymentLedger ledger,
  ) {
    final money = <String, List<PayrollDisbursement>>{};
    for (final paid in [
      for (final d in ledger.snapshot.disbursements) d,
      for (final m in ledger.book.manualDisbursements) m.disbursement,
    ]) {
      if (paid.paymentId == payment.id && paid.isLive) {
        (money[paid.staffMemberId.toLowerCase()] ??= []).add(paid);
      }
    }
    String? lastDay;
    for (final list in money.values) {
      list.sort((a, b) => a.paidAt.compareTo(b.paidAt));
      final day = PayrollPaymentHistory.dayOf(list.last.paidAt);
      if (lastDay == null || day.compareTo(lastDay) > 0) lastDay = day;
    }
    final closed = !payment.status.reserves;
    final lines = [
      for (final line in payment.lines)
        PayrollEntryLine(
          staffMemberId: line.staffMemberId,
          dueInCents: line.dueInCents,
          amountInCents: line.amountInCents,
          paidInCents: line.paidInCents,
          remainingInCents: closed
              ? 0
              : line.items.fold(
                  0,
                  (sum, item) =>
                      sum + ledger.remainingOf(item, line.staffMemberId),
                ),
          line: line,
          disbursements: money[line.staffMemberId.toLowerCase()] ?? const [],
        ),
    ]..sort(_byAmount);
    return PayrollPaymentEntry(
      payment: payment,
      day: lastDay ?? PayrollPaymentHistory.dayOf(payment.clientUpdatedAt),
      trancheRank: payment.trancheRank,
      lines: lines,
    );
  }

  factory PayrollPaymentEntry.ofHistory(
    PayrollHistoryGroup group,
    PayrollPaymentLedger ledger, {
    required int rank,
  }) {
    final money = <String, List<PayrollDisbursement>>{};
    for (final d in group.disbursements) {
      (money[d.staffMemberId.toLowerCase()] ??= []).add(d);
    }
    final lines = [
      for (final list in money.values)
        () {
          final paid = list.fold(0, (sum, d) => sum + d.amount.amountInCents);
          final staff = list.first.staffMemberId;
          // Le dû d'alors : le net, moins ce qui avait déjà été versé.
          final net = ledger.frozenLine(group.month, staff)?.netInCents;
          final first = list
              .map((d) => d.paidAt)
              .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
          final ids = {for (final d in list) d.id};
          final before = ledger.snapshot.disbursements
              .where(
                (d) =>
                    d.isLive &&
                    d.month == group.month &&
                    d.amount.currency == group.currency &&
                    d.staffMemberId.toLowerCase() == staff.toLowerCase() &&
                    !ids.contains(d.id) &&
                    d.paidAt.compareTo(first) < 0,
              )
              .fold(0, (sum, d) => sum + d.amount.amountInCents);
          final due = net == null || net - before < paid ? paid : net - before;
          return PayrollEntryLine(
            staffMemberId: staff,
            dueInCents: due,
            amountInCents: paid,
            paidInCents: paid,
            remainingInCents: 0,
            disbursements: list..sort((a, b) => a.paidAt.compareTo(b.paidAt)),
          );
        }(),
    ]..sort(_byAmount);
    return PayrollPaymentEntry(
      history: group,
      day: group.day,
      trancheRank: rank,
      lines: lines,
    );
  }

  static int _byAmount(PayrollEntryLine a, PayrollEntryLine b) {
    final byAmount = b.amountInCents.compareTo(a.amountInCents);
    return byAmount != 0
        ? byAmount
        : a.staffMemberId.compareTo(b.staffMemberId);
  }

  String get id => payment?.id ?? history!.key;

  bool get isHistory => history != null;

  PayrollPaymentKind get kind => payment?.kind ?? PayrollPaymentKind.salaries;

  /// `YYYY-MM`, salaires seulement.
  String? get month => payment?.month ?? history?.month;

  String get currency => payment?.currency ?? history!.currency;

  int get dueInCents => lines.fold(0, (sum, l) => sum + l.dueInCents);
  int get amountInCents => lines.fold(0, (sum, l) => sum + l.amountInCents);
  int get paidInCents => lines.fold(0, (sum, l) => sum + l.paidInCents);
  int get remainingInCents =>
      lines.fold(0, (sum, l) => sum + l.remainingInCents);

  /// Tous les versements sont faits sur la tablette, même si le serveur ne
  /// l'a pas encore dit.
  PayrollPaymentStatus get status {
    final payment = this.payment;
    if (payment == null) return PayrollPaymentStatus.paid;
    return payment.status == PayrollPaymentStatus.approved &&
            paidInCents > 0 &&
            remainingInCents <= 0
        ? PayrollPaymentStatus.paid
        : payment.status;
  }

  PayrollReviewStatus? get review =>
      status == PayrollPaymentStatus.cancelled ? null : payment?.reviewStatus;

  /// L'argent est sorti, en tout ou partie.
  bool get isPaid =>
      status == PayrollPaymentStatus.paid ||
      status == PayrollPaymentStatus.closed && paidInCents > 0;

  /// Ce que la liste chiffre : le versé d'un paiement fini, sinon le décidé.
  int get shownInCents =>
      status == PayrollPaymentStatus.paid ||
          status == PayrollPaymentStatus.closed
      ? paidInCents
      : amountInCents;

  /// La part non versée du dû.
  int get leftoverInCents {
    final left = dueInCents - shownInCents;
    return left < 0 ? 0 : left;
  }

  int get paidStaffCount => lines.where((l) => l.isPaid).length;

  PayrollEntryLine? line(String staffMemberId) {
    final wanted = staffMemberId.toLowerCase();
    for (final line in lines) {
      if (line.staffMemberId.toLowerCase() == wanted) return line;
    }
    return null;
  }

  @override
  List<Object?> get props => [payment, history, day, trancheRank, lines];
}
