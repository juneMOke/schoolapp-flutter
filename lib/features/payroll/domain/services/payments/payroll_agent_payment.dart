import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';

/// Un agent sur un paiement, et où en est son mois après ce paiement (R14).
class PayrollAgentPayment extends Equatable {
  final PayrollEntryLine line;

  /// Le mois de paie et sa ligne ; `null` : des arriérés, ou un mois absent de
  /// la tablette.
  final PayrollAgentMonth? month;

  /// Versé sur le mois hors de ce paiement.
  final int paidElsewhereInCents;

  /// Ce paiement : ce qui est remis, ou décidé tant que rien ne l'est.
  final int thisInCents;

  /// Tous les versements vivants du mois, dans l'ordre de l'argent.
  final List<PayrollDisbursement> tracking;

  const PayrollAgentPayment({
    required this.line,
    required this.thisInCents,
    this.month,
    this.paidElsewhereInCents = 0,
    this.tracking = const [],
  });

  factory PayrollAgentPayment.of(
    PayrollPaymentEntry entry,
    PayrollEntryLine line,
    PayrollPaymentLedger ledger,
  ) {
    final key = entry.month;
    final shown = entry.isPaid ? line.paidInCents : line.amountInCents;
    if (key == null) {
      return PayrollAgentPayment(
        line: line,
        thisInCents: shown,
        tracking: line.disbursements,
      );
    }
    final view = PayrollLedger.monthView(
      ledger.snapshot,
      key,
      book: ledger.book,
    );
    final salary = view.line(line.staffMemberId);
    final staff = line.staffMemberId.toLowerCase();
    final tracking = [
      for (final d in ledger.snapshot.disbursements)
        if (d.isLive &&
            d.month == key &&
            d.amount.currency == entry.currency &&
            d.staffMemberId.toLowerCase() == staff)
          d,
    ]..sort((a, b) => a.paidAt.compareTo(b.paidAt));
    final own = {for (final d in line.disbursements) d.id};
    return PayrollAgentPayment(
      line: line,
      thisInCents: shown,
      month: salary == null || salary.currency != entry.currency
          ? null
          : PayrollAgentMonth(view: view, line: salary),
      paidElsewhereInCents: tracking
          .where((d) => !own.contains(d.id))
          .fold(0, (sum, d) => sum + d.amount.amountInCents),
      tracking: tracking,
    );
  }

  int get leftInCents {
    final left = line.dueInCents - thisInCents;
    return left < 0 ? 0 : left;
  }

  int get netInCents => month?.line.netInCents ?? 0;

  /// Ce qui reste dû sur le mois une fois ce paiement fait.
  int get stillDueInCents {
    final left = netInCents - paidElsewhereInCents - thisInCents;
    return left < 0 ? 0 : left;
  }

  @override
  List<Object?> get props => [
    line,
    month,
    paidElsewhereInCents,
    thisInCents,
    tracking,
  ];
}
