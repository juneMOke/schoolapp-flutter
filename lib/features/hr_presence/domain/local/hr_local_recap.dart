import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_pay_book.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/attendance_summary.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_working_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_lock.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Le récapitulatif d'un mois calculé par la tablette : les règles
/// d'`AttendanceRecapService`.
///
/// Les minutes prestées et les absences non justifiées sont celles que lit la
/// Paie, **tous les jours** du mois ; les autres comptes portent sur les jours
/// de classe arrivés.
class HrLocalRecap {
  final PresenceSheet sheet;

  /// `null` pour qui ne voit pas la paie : aucun montant.
  final PayrollSnapshot? payroll;

  const HrLocalRecap(this.sheet, {required this.payroll});

  HrAttendanceRecap of(
    String month, {
    required StaffAttendanceLock? lock,
    required bool canClose,
    required bool canReopen,
    required bool isCurrentYear,
  }) {
    final summary = liveSummary(month);
    final book = _bookOf(month, summary);
    final period = sheet.period(
      SchoolDayCalendar.firstOf(month),
      SchoolClassDays.lastDayOf(month),
      alsoKeep: (member) {
        final agent = summary.of(member.id);
        return agent.workedMinutes > 0 || agent.unjustifiedAbsences > 0;
      },
    );
    final rows = [
      for (final row in period.rows)
        _row(row, month, summary.of(row.member.id), book),
    ];
    final total = PresenceTally.sum(period.rows.map((row) => row.tally));
    final closed = lock?.locked ?? false;
    final from = sheet.days.closableFrom(month);
    return HrAttendanceRecap(
      month: month,
      classDays: period.classDays.length,
      toDate: month == SchoolDayCalendar.monthOf(sheet.days.today),
      closed: closed,
      closedAt: closed ? lock?.lockedAt : null,
      closedBy: closed ? lock?.lockedByName : null,
      closable:
          !closed &&
          canClose &&
          from != null &&
          sheet.days.today.compareTo(from) >= 0,
      reopenable:
          closed &&
          canReopen &&
          isCurrentYear &&
          book?.status != HrRecapPayrollStatus.validated,
      absenceDeductionEnabled: book?.deductionEnabled ?? false,
      workingDays: PayrollWorkingDays.of(month),
      payrollStatus: book?.status ?? HrRecapPayrollStatus.none,
      unscored: total.unscored,
      totals: HrAttendanceRecapTotals(
        presenceRatePct: total.presenceRatePct,
        workedMinutes: rows.fold(0, (sum, row) => sum + row.workedMinutes),
        unjustifiedAbsences: rows.fold(
          0,
          (sum, row) => sum + row.unjustifiedAbsences,
        ),
        lateMinutes: total.lateMinutes,
        amounts: book == null ? null : HrLocalPayBook.totalsOf(rows),
      ),
      staff: rows,
      unscoredDays: [
        for (final day in period.classDays)
          if (sheet.tallyAll([day]).unscored case final count when count > 0)
            HrAttendanceUnscoredDay(date: day, staffCount: count),
      ],
      unjustifiedDays: _unjustifiedDays(month, period, book),
      closableFrom: from,
      source: HrPresenceSource.tablet,
    );
  }

  /// La ligne de paie d'un agent sur son mois ; `null` sans droit ou sans
  /// contrat.
  HrAttendanceAgentPay? agentPay(StaffMember member, String month) {
    final summary = liveSummary(month);
    final book = _bookOf(month, summary);
    final pay = book?.payOf(member.id);
    if (book == null || pay == null) return null;
    return HrAttendanceAgentPay(
      pay: pay,
      workingDays: PayrollWorkingDays.of(month),
      unjustifiedAbsences: summary.of(member.id).unjustifiedAbsences,
      workedMinutes: summary.of(member.id).workedMinutes,
      deductionEnabled: book.deductionEnabled,
      payrollStatus: book.status,
    );
  }

  HrLocalPayBook? payBook(String month) => _bookOf(month, liveSummary(month));

  HrLocalPayBook? _bookOf(String month, AttendanceSummary summary) =>
      switch (payroll) {
        final snapshot? => HrLocalPayBook.of(
          snapshot,
          month,
          attendance: summary,
        ),
        null => null,
      };

  /// Le pointage en direct du mois, tel que la Paie le lira une fois clos.
  AttendanceSummary liveSummary(String month) => AttendanceSummary(
    month: month,
    agents: {
      for (final member in sheet.members)
        if (_monthDays(member, month) case final marks when marks.isNotEmpty)
          member.id: _agentSummary(PresenceTally.sum(marks)),
    },
  );

  /// Le compte de chaque jour pointé du mois, jour de classe ou non.
  Iterable<PresenceTally> _monthDays(StaffMember member, String month) => [
    for (final day in (sheet.records[member.id] ?? const {}).keys)
      if (SchoolDayCalendar.monthOf(day) == month) sheet.tally(member, [day]),
  ];

  static AttendanceAgentSummary _agentSummary(PresenceTally tally) =>
      AttendanceAgentSummary(
        workedMinutes: tally.workedMinutes,
        unjustifiedAbsences: tally.unjustifiedAbsences,
        justifiedAbsences: tally.justifiedAbsences,
        lates: tally.late,
        lateMinutes: tally.lateMinutes,
      );

  HrAttendanceRecapRow _row(
    PresenceAgentTally row,
    String month,
    AttendanceAgentSummary summary,
    HrLocalPayBook? book,
  ) => HrAttendanceRecapRow(
    agent: PresenceSheet.identity(
      row.member,
      SchoolDayCalendar.firstOf(month),
      SchoolClassDays.lastDayOf(month),
    ),
    classDays: row.tally.dueDays,
    presences: row.tally.presences,
    late: row.tally.late,
    lateMinutes: row.tally.lateMinutes,
    justifiedAbsences: row.tally.justifiedAbsences,
    unjustifiedAbsences: summary.unjustifiedAbsences,
    unscored: row.tally.unscored,
    workedMinutes: summary.workedMinutes,
    amount: _hours(book, row.member, summary.workedMinutes),
    pay: book?.payOf(row.member.id),
  );

  static Money? _hours(HrLocalPayBook? book, StaffMember member, int minutes) =>
      book?.hourlyPay(member.id, minutes);

  /// Par date, puis par nom.
  List<HrAttendanceUnjustifiedDay> _unjustifiedDays(
    String month,
    PresencePeriod period,
    HrLocalPayBook? book,
  ) => [
    for (final day in SchoolDayCalendar.daysOf(month))
      for (final row in period.rows)
        if (sheet.marked(row.member.id, day) case final record?
            when record.status == PresenceStatus.absent && !record.isJustified)
          HrAttendanceUnjustifiedDay(
            staffMemberId: row.member.id,
            date: day,
            classDay: sheet.days.isClassDay(day),
            currency: book?.dailyDeductionOf(row.member.id)?.currency,
            deductionInCents: book
                ?.dailyDeductionOf(row.member.id)
                ?.amountInCents,
          ),
  ];
}
