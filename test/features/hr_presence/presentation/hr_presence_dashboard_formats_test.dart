import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';

import '../../../test_helpers/reference_formats.dart';
import '../hr_presence_builders.dart';
import 'hr_presence_dashboard_harness.dart';

/// Le tableau de bord aux formats de référence (AGENTS.md §« Écran neuf ») :
/// les alertes posées, un mois entier de barres et des noms longs, sans
/// débordement.
void main() {
  final month = [
    for (var day = 1; day <= 23; day++)
      if (DateTime(2026, 10, day).weekday <= DateTime.friday)
        barOf(
          '2026-10-${day.toString().padLeft(2, '0')}',
          rate: day == 23 ? null : 70 + day,
        ),
  ];
  final dashboard = dashboardOf(
    kpis: kpisOf(unscored: 6, lateMinutes: 1412),
    series: month,
    calendar: HrAttendanceCalendar(
      days: [for (final bar in month) bar.key],
      staff: [
        HrAttendanceCalendarRow(
          agent: staffRow(
            'a',
            lastName: 'KABASELE-TSHIMANGA',
            firstName: 'Marie-Béatrice',
            jobTitle: 'Professeure principale de mathématiques',
          ).agent,
          cells: [
            for (final (i, _) in month.indexed)
              HrAttendanceCell.values[i % HrAttendanceCell.values.length],
          ],
        ),
      ],
    ),
    staff: [
      staffRow(
        'a',
        lastName: 'KABASELE-TSHIMANGA',
        firstName: 'Marie-Béatrice',
        jobTitle: 'Professeure principale de mathématiques et de physique',
        kpis: kpisOf(rate: 62, late: 14, lateMinutes: 412, unjustified: 9),
      ),
      staffRow('b', lastName: 'MAYALA', firstName: 'Ruth'),
      staffRow(
        'c',
        lastName: 'ÉLONGO',
        firstName: 'Béatrice',
        kpis: kpisOf(rate: null),
      ),
    ],
  );

  final register = registerOf(
    members: [
      for (final id in ['a', 'b', 'c', 'd', 'e'])
        agentOf(
          id,
          'Kabasele-Tshimanga',
          'Marie-Béatrice',
          middleName: 'Wa Mulumba',
        ),
    ],
    marks: {
      'a': markOf('a', PresenceStatus.late, at: '07:52', late: 22),
      'b': markOf('b', PresenceStatus.absent),
    },
  );
  final overview = overviewOf(
    todo: const HrAttendanceTodo(
      unjustifiedAbsences: [
        HrAttendanceAgentCount(staffMemberId: 'a', count: 4),
        HrAttendanceAgentCount(staffMemberId: 'b', count: 3),
        HrAttendanceAgentCount(staffMemberId: 'c', count: 1),
      ],
      frequentLate: [HrAttendanceAgentCount(staffMemberId: 'a', count: 5)],
      unscoredBefore: 12,
      firstUnscoredDate: '2026-10-02',
    ),
    payEffect: const HrAttendancePayEffect(
      month: '2026-10',
      deductionEnabled: true,
      payrollStatus: HrRecapPayrollStatus.none,
      totals: [
        HrAttendanceDeduction(currency: 'USD', absenceDeductionInCents: 12550),
        HrAttendanceDeduction(
          currency: 'CDF',
          absenceDeductionInCents: 1234560000,
        ),
      ],
      top: [
        HrAttendanceDeduction(
          staffMemberId: 'a',
          currency: 'USD',
          absenceDeductionInCents: 12550,
        ),
      ],
    ),
  );

  testAtReferenceFormats('Tableau de bord des présences', (
    tester,
    format,
  ) async {
    await pumpHrPresenceDashboard(
      tester,
      server: FakeHrAttendanceStats(dashboard, overview: overview),
      unsynced: 3,
      size: null,
      register: register,
    );
    await tester.pumpAndSettle();
    expect(find.text('Ce matin'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.groups_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('KABASELE-TSHIMANGA Marie-Béatrice'), findsOneWidget);
  });

  testAtReferenceFormats('Tableau de bord sur l\'année, mois par mois', (
    tester,
    format,
  ) async {
    await pumpHrPresenceDashboard(
      tester,
      server: FakeHrAttendanceStats(
        dashboardOf(
          granularity: HrAttendanceGranularity.month,
          series: [
            for (var m = 9; m <= 12; m++)
              barOf('2026-${m.toString().padLeft(2, '0')}'),
            for (var m = 1; m <= 6; m++) barOf('2027-0$m'),
          ],
        ),
      ),
      size: null,
    );
    await tester.pumpAndSettle();
    expect(find.text('Présence mois par mois'), findsOneWidget);
  });
}
