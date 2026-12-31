import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';

enum PayrollInstallmentState {
  /// Retenue sur une paie verrouillée.
  taken,

  /// Rien n'a pu être retenu : le montant glisse au mois suivant.
  notTaken,

  /// Sur la paie en préparation.
  current,
  upcoming,
}

class PayrollInstallment extends Equatable {
  /// `YYYY-MM`.
  final String month;
  final int amountInCents;
  final PayrollInstallmentState state;

  const PayrollInstallment({
    required this.month,
    required this.amountInCents,
    required this.state,
  });

  @override
  List<Object?> get props => [month, amountInCents, state];
}

/// L'échéancier d'une avance, mois par mois : ce que les paies ont retenu, ce
/// que la paie en cours retient, puis ce qui reste, à la règle du moteur
/// (`PayrollAdvanceSchedule.deduct`) — une échéance non prélevée se rattrape.
abstract final class PayrollLoanSchedule {
  static const int _maxMonths = 60;

  static List<PayrollInstallment> of(
    SalaryAdvance advance,
    List<PayrollMonthView> history,
  ) {
    final views = {for (final view in history) view.month: view};
    final last = views.keys.fold('', (a, b) => a.compareTo(b) > 0 ? a : b);
    final amount = advance.amount.amountInCents;
    final result = <PayrollInstallment>[];
    var taken = 0;
    var matured = 0;
    var month = advance.firstMonth;
    for (var i = 0; i < _maxMonths && taken < amount; i++) {
      final due = _dueAt(matured + 1, advance.installments, amount) - taken;
      final view = views[month];
      final line = view?.line(advance.staffMemberId);
      final pays = line != null && line.currency == advance.amount.currency;
      final PayrollInstallment entry;
      if (pays || month.compareTo(last) < 0) {
        final got = pays ? _takenOn(line, advance.id) : 0;
        entry = PayrollInstallment(
          month: month,
          amountInCents: got > 0 ? got : due,
          state: !(view?.phase.isLocked ?? true)
              ? PayrollInstallmentState.current
              : got > 0
              ? PayrollInstallmentState.taken
              : PayrollInstallmentState.notTaken,
        );
        taken += got;
        // Un mois sans ligne dans la devise ne fait rien mûrir (Q4).
        if (pays) matured++;
      } else {
        entry = PayrollInstallment(
          month: month,
          amountInCents: due,
          state: PayrollInstallmentState.upcoming,
        );
        taken += due;
        matured++;
      }
      if (entry.amountInCents > 0) result.add(entry);
      month = PayrollMonth.next(month);
    }
    return result;
  }

  static int _dueAt(int rank, int installments, int amount) =>
      rank >= installments
      ? amount
      : PayrollMath.floorDiv(amount * rank, installments);

  static int _takenOn(PayrollLine line, String advanceId) => line.advances
      .where((advance) => advance.advanceId == advanceId)
      .fold(0, (sum, advance) => sum + advance.takenInCents);
}
