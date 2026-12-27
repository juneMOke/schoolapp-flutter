import 'package:school_app_flutter/features/hr_presence/data/models/hr_attendance_json.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Miroir de `GET /hr/attendance-stats/overview`.
abstract final class HrAttendanceOverviewModel {
  static HrAttendanceOverview fromJson(Map<String, dynamic> json) {
    final todo = HrAttendanceJson.map(json['todo']);
    final before = HrAttendanceJson.map(todo['unscoredBefore']);
    return HrAttendanceOverview(
      date: json['date'] as String,
      classDay: json['classDay'] as bool,
      trend: [
        for (final week in HrAttendanceJson.list(json['trend']))
          HrAttendanceWeek(
            weekStart: week['weekStart'] as String,
            scored: HrAttendanceJson.count(week, 'scored'),
            presenceRatePct: HrAttendanceJson.rate(week, 'presenceRatePct'),
            punctualityPct: HrAttendanceJson.rate(week, 'punctualityPct'),
          ),
      ],
      categories: [
        for (final row in HrAttendanceJson.list(json['categories']))
          HrAttendanceCategory(
            category: StaffCategory.fromWire(row['category'] as String?),
            staffCount: HrAttendanceJson.count(row, 'staffCount'),
            presenceRatePct: HrAttendanceJson.rate(row, 'presenceRatePct'),
            punctualityPct: HrAttendanceJson.rate(row, 'punctualityPct'),
          ),
      ],
      todo: HrAttendanceTodo(
        unjustifiedAbsences: _counts(todo['unjustifiedAbsences']),
        frequentLate: _counts(todo['frequentLate']),
        unscoredBefore: HrAttendanceJson.count(before, 'count'),
        firstUnscoredDate: before['firstDate'] as String?,
      ),
      payEffect: json['payEffect'] == null
          ? null
          : _payEffect(HrAttendanceJson.map(json['payEffect'])),
      situationAt: DateTime.tryParse(json['situationAt'] as String? ?? ''),
    );
  }

  static List<HrAttendanceAgentCount> _counts(Object? json) => [
    for (final agent in HrAttendanceJson.list(json))
      HrAttendanceAgentCount(
        staffMemberId: agent['staffMemberId'] as String,
        count: HrAttendanceJson.count(agent, 'count'),
      ),
  ];

  static HrAttendancePayEffect _payEffect(Map<String, dynamic> json) =>
      HrAttendancePayEffect(
        month: json['month'] as String,
        deductionEnabled: json['deductionEnabled'] as bool,
        payrollStatus: HrRecapPayrollStatus.fromWire(
          json['payrollStatus'] as String?,
        ),
        totals: _deductions(json['totals']),
        top: _deductions(json['top']),
      );

  static List<HrAttendanceDeduction> _deductions(Object? json) => [
    for (final row in HrAttendanceJson.list(json))
      HrAttendanceDeduction(
        staffMemberId: row['staffMemberId'] as String?,
        currency: row['currency'] as String,
        absenceDeductionInCents: HrAttendanceJson.count(
          row,
          'absenceDeductionInCents',
        ),
      ),
  ];
}
