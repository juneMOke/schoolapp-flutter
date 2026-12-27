import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_sheet.dart';
import 'package:school_app_flutter/features/hr_presence/domain/local/presence_tally.dart';

/// Le tableau de bord d'une période, calculé par la tablette : les règles
/// d'`AttendanceDashboardService`.
abstract final class HrLocalDashboardView {
  /// Au-delà, une barre par mois.
  static const int maxDailyBars = 31;

  static HrAttendanceDashboard of(
    PresenceSheet sheet, {
    required String from,
    required String to,
  }) {
    final period = sheet.period(from, to);
    final monthly = period.classDays.length > maxDailyBars;
    final buckets = <String, List<String>>{};
    for (final day in period.classDays) {
      (buckets[monthly ? SchoolDayCalendar.monthOf(day) : day] ??= []).add(day);
    }
    return HrAttendanceDashboard(
      from: period.from,
      to: period.to,
      classDays: period.classDays.length,
      staffCount: period.rows.length,
      granularity: monthly
          ? HrAttendanceGranularity.month
          : HrAttendanceGranularity.day,
      kpis: PresenceTally.sum(period.rows.map((row) => row.tally)).kpis,
      series: [
        for (final bucket in buckets.entries)
          _bar(bucket.key, sheet.tallyAll(bucket.value)),
      ],
      staff: [
        for (final row in [
          ...period.rows,
        ]..sort(PresenceSheet.leastAssiduousFirst))
          HrAttendanceStaffRow(
            agent: PresenceSheet.identity(row.member, period.from, period.to),
            kpis: row.tally.kpis,
          ),
      ],
      calendar: _calendar(sheet, period, from: from, to: to),
      source: HrPresenceSource.tablet,
    );
  }

  static HrAttendanceBar _bar(String key, PresenceTally tally) =>
      HrAttendanceBar(
        key: key,
        scored: tally.scored,
        presences: tally.presences,
        absences: tally.absences,
        presenceRatePct: tally.presenceRatePct,
        absenceRatePct: tally.absenceRatePct,
        onTime: tally.present,
        late: tally.late,
        unscored: tally.unscored,
        hourlyUnscored: tally.hourlyUnscored,
      );

  static HrAttendanceCalendar? _calendar(
    PresenceSheet sheet,
    PresencePeriod period, {
    required String from,
    required String to,
  }) {
    final span = SchoolDayCalendar.localDateOf(
      to,
    ).difference(SchoolDayCalendar.localDateOf(from));
    // Arrondi : un changement d'heure ne doit pas retirer un jour.
    if ((span.inHours / 24).round() + 1 > HrAttendanceCalendar.maxDays) {
      return null;
    }
    return HrAttendanceCalendar(
      days: period.classDays,
      staff: [
        for (final row in period.rows)
          HrAttendanceCalendarRow(
            agent: PresenceSheet.identity(row.member, period.from, period.to),
            cells: [
              for (final day in period.classDays) sheet.cell(row.member, day),
            ],
          ),
      ],
    );
  }
}
