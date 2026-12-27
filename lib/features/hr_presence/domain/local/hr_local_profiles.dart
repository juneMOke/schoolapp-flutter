import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';
import 'package:school_app_flutter/core/presence/domain/presence_profile.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_profile_rule.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// La fiche individuelle calculée par la tablette : la liste des profils, le
/// mois et l'année d'un agent.
class HrLocalProfiles {
  /// Mois montrés par la tendance d'un agent.
  static const int trendMonths = 6;

  final PresenceSheet sheet;

  /// L'année scolaire courante ; `null` entre deux années.
  final HrSchoolYear? year;

  const HrLocalProfiles(this.sheet, {required this.year});

  SchoolClassDays get _days => sheet.days;

  HrAttendanceProfiles profiles(HrProfileScope scope) {
    final month = scope.month;
    if (month != null) {
      return _profiles(
        sheet.period(
          SchoolDayCalendar.firstOf(month),
          SchoolClassDays.lastDayOf(month),
        ),
        month: month,
      );
    }
    final current = year;
    if (current == null) {
      return _profiles((
        from: _days.today,
        to: _days.today,
        classDays: const [],
        rows: const [],
      ));
    }
    return _profiles(
      sheet.period(current.from, current.to),
      schoolYear: current,
    );
  }

  HrAttendanceProfiles _profiles(
    PresencePeriod period, {
    String? month,
    HrSchoolYear? schoolYear,
  }) {
    final staff = [
      for (final row in period.rows) _row(row, period, schoolYear: schoolYear),
    ];
    return HrAttendanceProfiles(
      month: month,
      schoolYear: schoolYear,
      from: period.from,
      to: period.to,
      classDays: period.classDays.length,
      profileCounts: {
        for (final profile in PresenceProfile.values)
          profile: staff.where((row) => row.profile == profile).length,
      },
      staff: staff,
      presenceRatePct: PresenceTally.sum(
        period.rows.map((row) => row.tally),
      ).presenceRatePct,
      source: HrPresenceSource.tablet,
    );
  }

  HrAttendanceProfileRow _row(
    PresenceAgentTally row,
    PresencePeriod period, {
    HrSchoolYear? schoolYear,
  }) {
    final tally = row.tally;
    return HrAttendanceProfileRow(
      agent: PresenceSheet.identity(row.member, period.from, period.to),
      scored: tally.scored,
      presenceRatePct: tally.presenceRatePct,
      lateRatePct: tally.lateRatePct,
      absenceRatePct: tally.absenceRatePct,
      profile: PresenceProfileRule.of(tally),
      late: tally.late,
      lateMinutes: tally.lateMinutes,
      justifiedAbsences: tally.justifiedAbsences,
      unjustifiedAbsences: tally.unjustifiedAbsences,
      unscored: tally.unscored,
      months: schoolYear == null ? const [] : _months(row.member, schoolYear),
    );
  }

  HrAttendanceAgentYear agentYear(StaffMember member) {
    final current = year;
    final today = _days.today;
    if (current == null) {
      return HrAttendanceAgentYear(
        schoolYear: null,
        agent: PresenceSheet.identity(member, today, today),
        profile: PresenceProfile.notEvaluated,
        kpis: PresenceTally.empty.kpis,
        months: const [],
        source: HrPresenceSource.tablet,
      );
    }
    final upTo = current.to.compareTo(today) > 0 ? today : current.to;
    final tally = sheet.tally(
      member,
      _days.heldBetween(current.from, current.to),
    );
    return HrAttendanceAgentYear(
      schoolYear: current,
      agent: PresenceSheet.identity(member, current.from, upTo),
      profile: PresenceProfileRule.of(tally),
      kpis: tally.kpis,
      months: _months(member, current),
      source: HrPresenceSource.tablet,
    );
  }

  List<HrAttendanceMonthSummary> _months(
    StaffMember member,
    HrSchoolYear year,
  ) => [
    for (
      var month = SchoolDayCalendar.monthOf(year.from);
      month.compareTo(SchoolDayCalendar.monthOf(year.to)) <= 0;
      month = SchoolDayCalendar.addMonths(month, 1)
    )
      _month(member, month, year),
  ];

  HrAttendanceMonthSummary _month(
    StaffMember member,
    String month,
    HrSchoolYear year,
  ) {
    final first = SchoolDayCalendar.firstOf(month);
    final last = SchoolClassDays.lastDayOf(month);
    final from = first.compareTo(year.from) < 0 ? year.from : first;
    final to = last.compareTo(year.to) > 0 ? year.to : last;
    final held = _days.heldBetween(from, to);
    final tally = sheet.tally(member, held);
    return HrAttendanceMonthSummary(
      month: month,
      state: first.compareTo(_days.today) > 0
          ? HrAttendanceMonthState.future
          : _days.between(from, to).isEmpty
          ? HrAttendanceMonthState.holiday
          : HrAttendanceMonthState.classMonth,
      classDays: held.length,
      scored: tally.scored,
      presenceRatePct: tally.presenceRatePct,
      lateRatePct: tally.lateRatePct,
      absenceRatePct: tally.absenceRatePct,
      profile: PresenceProfileRule.of(tally),
    );
  }

  HrAttendanceAgentMonth agentMonth(
    StaffMember member,
    String month, {
    HrAttendanceAgentPay? pay,
  }) {
    final held = _days.heldIn(month);
    final tally = sheet.tally(member, held);
    return HrAttendanceAgentMonth(
      month: month,
      classDays: held.length,
      toDate: month == SchoolDayCalendar.monthOf(_days.today),
      agent: PresenceSheet.identity(
        member,
        SchoolDayCalendar.firstOf(month),
        SchoolClassDays.lastDayOf(month),
      ),
      profile: PresenceProfileRule.of(tally),
      kpis: tally.kpis,
      days: [for (final day in _days.of(month)) _day(member, day)],
      trend: [
        for (final trendMonth in _trendMonths(month))
          HrAttendanceTrendPoint(
            month: trendMonth,
            presenceRatePct: sheet
                .tally(member, _days.heldIn(trendMonth))
                .presenceRatePct,
          ),
      ],
      payEffect: pay,
      averageArrival: _averageArrival(member, held),
      source: HrPresenceSource.tablet,
    );
  }

  /// À la minute la plus proche, demi vers le haut.
  String? _averageArrival(StaffMember member, List<String> held) {
    final arrivals = [
      for (final day in held) ?sheet.marked(member.id, day)?.arrival?.minutes,
    ];
    if (arrivals.isEmpty) return null;
    final average = PayrollMath.roundDiv(
      arrivals.fold(0, (sum, minutes) => sum + minutes),
      arrivals.length,
    );
    return ClockTime.fromMinutes(average).wire;
  }

  /// Les derniers mois de classe jusqu'à [month], dans l'année courante : la
  /// tablette n'a pas les pointages de l'année d'avant, un mois vide mentirait.
  List<String> _trendMonths(String month) {
    final start = year?.from;
    final months = <String>[];
    var candidate = month;
    while (months.length < trendMonths &&
        start != null &&
        candidate.compareTo(SchoolDayCalendar.monthOf(start)) >= 0) {
      if (_days.of(candidate).isNotEmpty) months.insert(0, candidate);
      candidate = SchoolDayCalendar.addMonths(candidate, -1);
    }
    return months;
  }

  HrAttendanceDay _day(StaffMember member, String day) {
    final record = sheet.records[member.id]?[day];
    return HrAttendanceDay(
      date: day,
      status: record?.status ?? PresenceStatus.none,
      arrival: record?.arrival?.wire,
      departure: record?.departure?.wire,
      lateMinutes: record?.lateMinutes ?? 0,
      workedMinutes: record?.workedMinutes ?? 0,
      reason: record?.justification?.reason,
      note: record?.justification?.note,
      future: day.compareTo(_days.today) > 0,
    );
  }
}
