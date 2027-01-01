import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_name_order.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/hr_local_pay_book.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/school_class_days.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';

/// Les cartes du tableau de bord qui ne suivent pas la période, calculées par
/// la tablette sur le mois en cours.
abstract final class HrLocalOverview {
  static HrAttendanceOverview of(
    PresenceSheet sheet, {
    required HrSchoolYear? year,
    required HrLocalPayBook? book,
  }) {
    final today = sheet.days.today;
    final month = SchoolDayCalendar.monthOf(today);
    final period = sheet.period(SchoolDayCalendar.firstOf(month), today);
    return HrAttendanceOverview(
      date: today,
      classDay: sheet.days.isClassDay(today),
      trend: _trend(sheet, year),
      categories: _categories(period.rows),
      todo: _todo(sheet, period),
      payEffect: book == null ? null : _payEffect(sheet, month, book),
      source: HrPresenceSource.tablet,
    );
  }

  /// Les dernières semaines de classe de l'année **courante**.
  static List<HrAttendanceWeek> _trend(
    PresenceSheet sheet,
    HrSchoolYear? year,
  ) {
    if (year == null) return const [];
    final weeks = <String, List<String>>{};
    for (final day in sheet.days.heldBetween(year.from, year.to)) {
      (weeks[SchoolClassDays.weekStartOf(day)] ??= []).add(day);
    }
    final starts = weeks.keys.toList();
    final skipped = starts.length - HrAttendanceOverview.trendWeeks;
    return [
      for (final start in starts.skip(skipped < 0 ? 0 : skipped))
        if (sheet.tallyAll(weeks[start]!) case final tally)
          HrAttendanceWeek(
            weekStart: start,
            scored: tally.scored,
            presenceRatePct: tally.presenceRatePct,
            punctualityPct: tally.punctualityPct,
          ),
    ];
  }

  static List<HrAttendanceCategory> _categories(
    List<PresenceAgentTally> rows,
  ) => [
    for (final category in [...StaffCategory.values, null])
      if ([
            for (final row in rows)
              if (row.member.category == category) row.tally,
          ]
          case final tallies when tallies.isNotEmpty)
        if (PresenceTally.sum(tallies) case final total)
          HrAttendanceCategory(
            category: category,
            staffCount: tallies.length,
            presenceRatePct: total.presenceRatePct,
            punctualityPct: total.punctualityPct,
          ),
  ];

  static HrAttendanceTodo _todo(PresenceSheet sheet, PresencePeriod period) {
    final before = [
      for (final day in period.classDays)
        if (day.compareTo(sheet.days.today) < 0) day,
    ];
    final holes = [
      for (final day in before)
        if (sheet.tallyAll([day]).unscored case final count when count > 0)
          (day: day, count: count),
    ];
    return HrAttendanceTodo(
      unjustifiedAbsences: _counts(
        period.rows,
        (tally) => tally.unjustifiedAbsences,
        atLeast: 1,
      ),
      frequentLate: _counts(
        period.rows,
        (tally) => tally.late,
        atLeast: HrAttendanceTodo.frequentLateness,
      ),
      unscoredBefore: holes.fold(0, (sum, hole) => sum + hole.count),
      firstUnscoredDate: holes.isEmpty ? null : holes.first.day,
    );
  }

  /// Du plus grand nombre au plus petit, puis par nom.
  static List<HrAttendanceAgentCount> _counts(
    List<PresenceAgentTally> rows,
    int Function(PresenceTally tally) of, {
    required int atLeast,
  }) {
    final kept =
        [
          for (final row in rows)
            if (of(row.tally) >= atLeast) row,
        ]..sort((a, b) {
          final byCount = of(b.tally).compareTo(of(a.tally));
          return byCount != 0
              ? byCount
              : HrNameOrder.compare(a.member, b.member);
        });
    return [
      for (final row in kept)
        HrAttendanceAgentCount(
          staffMemberId: row.member.id,
          count: of(row.tally),
        ),
    ];
  }

  static HrAttendancePayEffect _payEffect(
    PresenceSheet sheet,
    String month,
    HrLocalPayBook book,
  ) {
    final members = {for (final member in sheet.members) member.id: member};
    final byCurrency = <String, List<({StaffMember member, int cents})>>{};
    for (final line in book.lines) {
      final cents = book.payOf(line.staffMemberId)?.absenceDeductionInCents;
      final member = members[line.staffMemberId];
      if (member == null || cents == null || cents <= 0) continue;
      (byCurrency[line.currency] ??= []).add((member: member, cents: cents));
    }
    final currencies = byCurrency.keys.toList()..sort();
    for (final agents in byCurrency.values) {
      agents.sort((a, b) {
        final byAmount = b.cents.compareTo(a.cents);
        return byAmount != 0
            ? byAmount
            : HrNameOrder.compare(a.member, b.member);
      });
    }
    return HrAttendancePayEffect(
      month: month,
      deductionEnabled: book.deductionEnabled,
      payrollStatus: book.status,
      totals: [
        for (final currency in currencies)
          HrAttendanceDeduction(
            currency: currency,
            absenceDeductionInCents: byCurrency[currency]!.fold(
              0,
              (sum, agent) => sum + agent.cents,
            ),
          ),
      ],
      top: [
        for (final currency in currencies)
          for (final agent in byCurrency[currency]!.take(
            HrAttendancePayEffect.topSize,
          ))
            HrAttendanceDeduction(
              staffMemberId: agent.member.id,
              currency: currency,
              absenceDeductionInCents: agent.cents,
            ),
      ],
    );
  }
}
