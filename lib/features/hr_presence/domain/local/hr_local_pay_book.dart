import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/attendance_summary.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_contract_picker.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_engine.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Ce que la paie d'un mois donne pour chaque agent, par le **moteur du
/// livre** : les lignes figées d'une paie validée, sinon son calcul sur le
/// pointage en direct. Aucun calcul de paie n'est refait ici.
class HrLocalPayBook {
  final PayrollSnapshot _snapshot;
  final String _month;
  final HrRecapPayrollStatus status;
  final Map<String, PayrollLine> _lines;

  const HrLocalPayBook._(this._snapshot, this._month, this.status, this._lines);

  factory HrLocalPayBook.of(
    PayrollSnapshot snapshot,
    String month, {
    required AttendanceSummary attendance,
  }) {
    final header = snapshot.headers[month];
    final frozen = header?.status == PayrollStatus.validated
        ? snapshot.frozenLines[month]
        : null;
    final lines =
        frozen ??
        PayrollEngine.compute(
          PayrollLedger.inputOf(snapshot, month, attendance: attendance),
        ).lines;
    return HrLocalPayBook._(
      snapshot,
      month,
      HrRecapPayrollStatus.fromWire(header?.status.wire),
      {for (final line in lines) line.staffMemberId: line},
    );
  }

  bool get deductionEnabled => _snapshot.settings.absenceDeductionEnabled;

  Iterable<PayrollLine> get lines => _lines.values;

  HrAttendanceRecapPay? payOf(String staffMemberId) {
    final line = _lines[staffMemberId];
    if (line == null) return null;
    final hourly = _hourly(line);
    final divisor = line.deductions.workDaysDivisor;
    return HrAttendanceRecapPay(
      currency: line.currency,
      baseInCents: line.baseInCents,
      grossInCents: line.grossInCents,
      dailyRateInCents: hourly || divisor == null
          ? null
          : PayrollMath.roundDiv(line.baseInCents, divisor),
      absenceDeductionInCents: hourly ? null : line.deductions.absenceInCents,
      grossAfterAbsenceInCents:
          line.grossInCents - line.deductions.absenceInCents,
      hourlyRateInCents: hourly ? line.baseRateInCents : null,
    );
  }

  /// Une journée d'absence de l'agent, à titre indicatif ; `null` si elle ne
  /// se retient pas (vacataire à l'heure, retenue coupée).
  Money? dailyDeductionOf(String staffMemberId) {
    final pay = deductionEnabled ? payOf(staffMemberId) : null;
    final daily = pay?.dailyRateInCents;
    return pay == null || daily == null ? null : Money(daily, pay.currency);
  }

  /// Minutes × taux du contrat ; `null` s'il n'est pas payé à l'heure.
  Money? hourlyPay(String staffMemberId, int minutes) {
    final contract = PayrollContractPicker.pick(
      _snapshot.contractsByMember[staffMemberId] ?? const [],
      _month,
    );
    final amount = contract?.amount;
    if (contract == null || amount == null) return null;
    if (!contract.asPeriod.isHourlyVacataire) return null;
    return Money(
      PayrollMath.roundDiv(minutes * amount.amountInCents, 60),
      amount.currency,
    );
  }

  static bool _hourly(PayrollLine line) =>
      line.contractKind == StaffContractKind.vacataire && line.isHourly;

  /// Les totaux par devise, jamais additionnés entre eux.
  static List<HrAttendanceRecapAmount> totalsOf(
    List<HrAttendanceRecapRow> rows,
  ) {
    final currencies = {
      for (final row in rows) ...[?row.amount?.currency, ?row.pay?.currency],
    }.toList()..sort();
    return [
      for (final currency in currencies)
        HrAttendanceRecapAmount(
          currency: currency,
          hoursInCents: rows
              .map((row) => row.amount)
              .nonNulls
              .where((amount) => amount.currency == currency)
              .fold(0, (sum, amount) => sum + amount.amountInCents),
          baseInCents: _sum(rows, currency, (pay) => pay.baseInCents),
          grossInCents: _sum(rows, currency, (pay) => pay.grossInCents),
          absenceDeductionInCents: _sum(
            rows,
            currency,
            (pay) => pay.absenceDeductionInCents ?? 0,
          ),
          grossAfterAbsenceInCents: _sum(
            rows,
            currency,
            (pay) => pay.grossAfterAbsenceInCents,
          ),
        ),
    ];
  }

  static int _sum(
    List<HrAttendanceRecapRow> rows,
    String currency,
    int Function(HrAttendanceRecapPay pay) of,
  ) => rows
      .map((row) => row.pay)
      .nonNulls
      .where((pay) => pay.currency == currency)
      .fold(0, (sum, pay) => sum + of(pay));
}
