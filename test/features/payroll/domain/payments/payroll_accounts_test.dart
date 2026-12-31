import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_account.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_accounts.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_agent_situations.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_loan_schedule.dart';

import '../../presentation/v2/payroll_v2_fixtures.dart';

/// Les comptes des Dossiers salariés : la même dette que le registre des
/// arriérés, un état du compte qui la retrouve, un échéancier qui rend tout.
void main() {
  const current = '2026-09';
  final snapshot = PayrollV2School.snapshot();
  final ledger = PayrollPaymentLedger(snapshot, PayrollV2School.book());
  final view = PayrollLedger.monthView(snapshot, current);
  final List<PayrollMonthView> history = [
    for (final month in [...PayrollV2School.months, current])
      PayrollLedger.monthView(snapshot, month),
  ];
  final List<PayrollStaffAccount> accounts = PayrollAccounts.of(ledger, view);

  PayrollStaffAccount account(int i) =>
      accounts.firstWhere((a) => a.staffMemberId == PayrollV2School.id(i));

  List<PayrollStatementRow> statement(int i) => PayrollAccounts.statementOf(
    ledger,
    PayrollAgentSituations.of(
      snapshot,
      history,
      staffMemberId: PayrollV2School.id(i),
      year: '2026',
      currentMonth: current,
    ),
  );

  test('la somme des comptes est la dette de l école', () {
    final sum = accounts.fold(0, (s, a) => s + (a.owedByCurrency['USD'] ?? 0));
    expect(sum, ledger.totalDueInCents('USD'));
    expect(sum, greaterThan(0));
  });

  test('un arriéré créé à la main compte dans le dossier', () {
    expect(account(2).owedByCurrency['USD'], 12000);
    expect(account(2).isOwed, isTrue);
  });

  test('le solde cumulé retrouve le dû, hors arriérés créés à la main', () {
    for (final i in [0, 1, 9]) {
      final rows = statement(i);
      expect(rows.first.cumulatedInCents, isNull, reason: 'mois en cours');
      expect(rows[1].cumulatedInCents, account(i).owedByCurrency['USD']);
    }
    expect(statement(2)[1].cumulatedInCents, 0);
  });

  test('un reste décidé est différé, un acompte est partiel', () {
    final rows = {for (final row in statement(1)) row.month.month: row};
    expect(rows['2026-08']!.standing, PayrollSettlementStatus.deferred);
    expect(rows['2026-07']!.standing, PayrollSettlementStatus.partial);
    expect(rows['2026-06']!.standing, PayrollSettlementStatus.settled);
  });

  test("l'échéancier rend tout le montant, échéance manquée comprise", () {
    final loan = snapshot.advances.first;
    final schedule = PayrollLoanSchedule.of(loan, history);
    expect(schedule.first.state, PayrollInstallmentState.notTaken);
    expect(
      schedule
          .where((e) => e.state != PayrollInstallmentState.notTaken)
          .fold(0, (sum, e) => sum + e.amountInCents),
      loan.amount.amountInCents,
    );
  });
}
