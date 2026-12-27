import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_month.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent_year.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';

/// Les réponses de la tablette écrites comme le JSON des routes, pour les
/// comparer mot à mot aux vecteurs partagés avec le serveur.
abstract final class HrPresenceWire {
  static Map<String, Object?> dashboard(HrAttendanceDashboard value) => {
    'from': value.from,
    'to': value.to,
    'classDays': value.classDays,
    'staffCount': value.staffCount,
    'granularity': value.granularity.wire,
    'kpis': _kpis(value.kpis),
    'series': [
      for (final bar in value.series)
        {
          'key': bar.key,
          'scored': bar.scored,
          'presences': bar.presences,
          'absences': bar.absences,
          'presenceRatePct': bar.presenceRatePct,
          'absenceRatePct': bar.absenceRatePct,
          'onTime': bar.onTime,
          'late': bar.late,
          'unscored': bar.unscored,
          'hourlyUnscored': bar.hourlyUnscored,
        },
    ],
    'staff': [
      for (final row in value.staff)
        {'staffMemberId': row.agent.staffMemberId, ..._kpis(row.kpis)},
    ],
    'calendar': switch (value.calendar) {
      null => null,
      final calendar => {
        'days': calendar.days,
        'staff': [
          for (final row in calendar.staff)
            {
              'staffMemberId': row.agent.staffMemberId,
              'cells': [for (final cell in row.cells) cell.wire],
            },
        ],
      },
    },
  };

  static Map<String, Object?> overview(HrAttendanceOverview value) => {
    'date': value.date,
    'classDay': value.classDay,
    'trend': [
      for (final week in value.trend)
        {
          'weekStart': week.weekStart,
          'scored': week.scored,
          'presenceRatePct': week.presenceRatePct,
          'punctualityPct': week.punctualityPct,
        },
    ],
    'categories': [
      for (final category in value.categories)
        {
          'category': category.category?.wire,
          'staffCount': category.staffCount,
          'presenceRatePct': category.presenceRatePct,
          'punctualityPct': category.punctualityPct,
        },
    ],
    'todo': {
      'unjustifiedAbsences': _counts(value.todo.unjustifiedAbsences),
      'frequentLate': _counts(value.todo.frequentLate),
      'unscoredBefore': {
        'count': value.todo.unscoredBefore,
        'firstDate': value.todo.firstUnscoredDate,
      },
    },
  };

  static Map<String, Object?> profiles(HrAttendanceProfiles value) => {
    'month': value.month,
    'from': value.from,
    'to': value.to,
    'classDays': value.classDays,
    'profileCounts': {
      for (final entry in value.profileCounts.entries)
        entry.key.wire: entry.value,
    },
    'presenceRatePct': value.presenceRatePct,
    'staff': [
      for (final row in value.staff)
        {
          'staffMemberId': row.agent.staffMemberId,
          'scored': row.scored,
          'presenceRatePct': row.presenceRatePct,
          'lateRatePct': row.lateRatePct,
          'absenceRatePct': row.absenceRatePct,
          'profile': row.profile.wire,
          'late': row.late,
          'lateMinutes': row.lateMinutes,
          'justifiedAbsences': row.justifiedAbsences,
          'unjustifiedAbsences': row.unjustifiedAbsences,
          'unscored': row.unscored,
          'months': value.month == null ? _months(row.months) : null,
        },
    ],
  };

  static Map<String, Object?> agentMonth(HrAttendanceAgentMonth value) => {
    'month': value.month,
    'classDays': value.classDays,
    'profile': value.profile.wire,
    'kpis': _kpis(value.kpis),
    'averageArrival': value.averageArrival,
  };

  static Map<String, Object?> recap(HrAttendanceRecap value) => {
    'month': value.month,
    'classDays': value.classDays,
    'unscored': value.unscored,
    'closableFrom': value.closableFrom,
    'totals': {
      'presenceRatePct': value.totals.presenceRatePct,
      'lateMinutes': value.totals.lateMinutes,
      'workedMinutes': value.totals.workedMinutes,
      'unjustifiedAbsences': value.totals.unjustifiedAbsences,
    },
    'staff': [
      for (final row in value.staff)
        {
          'staffMemberId': row.agent.staffMemberId,
          'presences': row.presences,
          'late': row.late,
          'lateMinutes': row.lateMinutes,
          'justifiedAbsences': row.justifiedAbsences,
          'unjustifiedAbsences': row.unjustifiedAbsences,
          'unscored': row.unscored,
          'workedMinutes': row.workedMinutes,
        },
    ],
    'unscoredDays': [
      for (final day in value.unscoredDays)
        {'date': day.date, 'staffCount': day.staffCount},
    ],
    'unjustifiedDays': [
      for (final day in value.unjustifiedDays)
        {
          'staffMemberId': day.staffMemberId,
          'date': day.date,
          'classDay': day.classDay,
        },
    ],
  };

  static List<Object?> _months(List<HrAttendanceMonthSummary> months) => [
    for (final month in months)
      {
        'month': month.month,
        'state': month.state.wire,
        'classDays': month.classDays,
        'scored': month.scored,
        'presenceRatePct': month.presenceRatePct,
        'lateRatePct': month.lateRatePct,
        'absenceRatePct': month.absenceRatePct,
        'profile': month.profile.wire,
      },
  ];

  static List<Object?> _counts(List<HrAttendanceAgentCount> counts) => [
    for (final row in counts)
      {'staffMemberId': row.staffMemberId, 'count': row.count},
  ];

  static Map<String, Object?> _kpis(HrAttendanceKpis value) => {
    'scored': value.scored,
    'presences': value.presences,
    'presenceRatePct': value.presenceRatePct,
    'absenceRatePct': value.absenceRatePct,
    'late': value.late,
    'lateRatePct': value.lateRatePct,
    'lateMinutes': value.lateMinutes,
    'punctualityPct': value.punctualityPct,
    'justifiedAbsences': value.justifiedAbsences,
    'unjustifiedAbsences': value.unjustifiedAbsences,
    'unscored': value.unscored,
    'workedMinutes': value.workedMinutes,
  };
}
