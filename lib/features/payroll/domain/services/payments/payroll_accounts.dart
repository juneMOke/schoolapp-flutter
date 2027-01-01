import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_agent_situations.dart';

/// Les comptes des agents (Dossiers salariés), dérivés de la tablette. La dette
/// est celle de [PayrollPaymentLedger], la même que dans les Arriérés.
abstract final class PayrollAccounts {
  /// Un compte par agent de la paie du mois en cours, dans l'ordre de l'état
  /// civil ; puis ceux qui n'y sont plus et à qui l'école doit encore, ou qui
  /// remboursent un prêt : sans eux, la liste ne ferait pas le total.
  static List<PayrollStaffAccount> of(
    PayrollPaymentLedger ledger,
    PayrollMonthView current,
  ) {
    final snapshot = ledger.snapshot;
    final owed = {
      for (final currency in ledger.dueCurrencies)
        currency: ledger.dueByStaff(currency),
    };
    final loans = <String, Map<String, int>>{};
    for (final advance in snapshot.advances) {
      if (!advance.isOngoing) continue;
      final mine = loans[advance.staffMemberId.toLowerCase()] ??= {};
      final currency = advance.amount.currency;
      mine[currency] = (mine[currency] ?? 0) + advance.remainingInCents;
    }
    final ids = <String, String>{
      for (final id in PayrollAgentSituations.roster(snapshot, current))
        id.toLowerCase(): id,
    };
    for (final id in [
      for (final due in owed.values) ...due.keys,
      ...loans.keys,
    ]) {
      ids[id] ??= snapshot.member(id)?.id ?? id;
    }
    final year = current.month.substring(0, 4);
    return [
      for (final MapEntry(key: key, value: id) in ids.entries)
        _account(
          ledger,
          current,
          id,
          year: year,
          owed: {
            for (final entry in owed.entries) entry.key: ?entry.value[key],
          },
          loans: loans[key] ?? const {},
        ),
    ];
  }

  static PayrollStaffAccount _account(
    PayrollPaymentLedger ledger,
    PayrollMonthView current,
    String id, {
    required String year,
    required Map<String, int> owed,
    required Map<String, int> loans,
  }) {
    final payments = paymentsOf(ledger, id);
    final line = current.line(id);
    return PayrollStaffAccount(
      staffMemberId: id,
      receivedByCurrency: receivedIn(ledger, id, year),
      owedByCurrency: owed,
      loansByCurrency: loans,
      currentLine: line,
      currentLeftInCents: line == null
          ? 0
          : ledger.isLocked(current.month)
          ? ledger.leftOf(line)
          : line.netInCents,
      lastPayment: payments.firstOrNull,
    );
  }

  /// Ce que l'agent a reçu dans l'année civile [year], salaires et arriérés,
  /// au jour où l'argent est sorti. Une ligne v1, payée sans versement
  /// enregistré, compte sur son mois.
  static Map<String, int> receivedIn(
    PayrollPaymentLedger ledger,
    String staffMemberId,
    String year,
  ) {
    final received = <String, int>{};
    void add(String currency, int cents) {
      if (cents > 0) received[currency] = (received[currency] ?? 0) + cents;
    }

    for (final payment in paymentsOf(ledger, staffMemberId)) {
      if (payment.paidAt.startsWith(year)) {
        add(payment.currency, payment.amountInCents);
      }
    }
    for (final entry in ledger.snapshot.frozenLines.entries) {
      if (!entry.key.startsWith(year) || !ledger.isLocked(entry.key)) continue;
      final line = ledger.frozenLine(entry.key, staffMemberId);
      if (line != null && line.formulaVersion < 2) {
        add(line.currency, line.netInCents);
      }
    }
    return received;
  }

  /// Les versements vivants d'un agent, le plus récent d'abord.
  static List<PayrollReceivedPayment> paymentsOf(
    PayrollPaymentLedger ledger,
    String staffMemberId,
  ) {
    final wanted = staffMemberId.toLowerCase();
    bool mine(PayrollDisbursement d) =>
        d.isLive &&
        d.amount.amountInCents > 0 &&
        d.staffMemberId.toLowerCase() == wanted;
    PayrollReceivedPayment of(
      PayrollDisbursement d, {
      required bool arrears,
      bool manual = false,
    }) => PayrollReceivedPayment(
      paidAt: d.paidAt,
      month: d.month,
      currency: d.amount.currency,
      amountInCents: d.amount.amountInCents,
      isArrears: arrears,
      isManual: manual,
    );
    return [
      for (final d in ledger.snapshot.disbursements)
        if (mine(d))
          of(
            d,
            arrears: switch (d.paymentId) {
              final id? =>
                ledger.book.payment(id)?.kind == PayrollPaymentKind.arrears,
              null => false,
            },
          ),
      for (final entry in ledger.book.manualDisbursements)
        if (mine(entry.disbursement))
          of(entry.disbursement, arrears: true, manual: true),
    ]..sort((a, b) => b.paidAt.compareTo(a.paidAt));
  }

  /// Où en est un salaire figé : ce qui est différé se lit dans les paiements
  /// (§3.4), pas seulement sur la ligne.
  static PayrollSettlementStatus standingOf(
    PayrollPaymentLedger ledger,
    PayrollLine line,
  ) {
    if (line.netInCents <= 0) return PayrollSettlementStatus.nothingToPay;
    if (ledger.leftOf(line) <= 0) return PayrollSettlementStatus.settled;
    final progress = ledger.progressOf(line);
    if (progress.unpaidInCents == 0) return PayrollSettlementStatus.deferred;
    return progress.paidInCents > 0
        ? PayrollSettlementStatus.partial
        : PayrollSettlementStatus.unpaid;
  }

  /// L'état du compte, un mois par ligne, du plus récent au plus ancien.
  static List<PayrollStatementRow> statementOf(
    PayrollPaymentLedger ledger,
    PayrollAgentSituation situation,
  ) {
    final payments = paymentsOf(ledger, situation.staffMemberId);
    final cumulated = <String, int>{};
    final rows = <PayrollStatementRow>[];
    for (final month in situation.months.reversed) {
      final line = month.line;
      // Seul un mois verrouillé compte dans le solde.
      final counts = month.isFrozen;
      final left = counts ? ledger.leftOf(line) : line.netInCents;
      if (counts) {
        cumulated[line.currency] = (cumulated[line.currency] ?? 0) + left;
      }
      rows.add(
        PayrollStatementRow(
          month: month,
          receivedInCents: !counts
              ? 0
              : month.isLegacy
              ? line.netInCents
              : ledger.paidOf(line),
          leftInCents: left,
          standing: counts ? standingOf(ledger, line) : null,
          payments: [
            for (final payment in payments)
              if (!payment.isManual &&
                  payment.month == month.month &&
                  payment.currency == line.currency)
                payment,
          ],
          cumulatedInCents: counts ? cumulated[line.currency]! : null,
        ),
      );
    }
    return rows.reversed.toList();
  }
}
