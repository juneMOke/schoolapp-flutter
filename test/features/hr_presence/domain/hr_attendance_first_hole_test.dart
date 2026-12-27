import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_dashboard.dart';

import '../hr_presence_builders.dart';

void main() {
  test('jour par jour : le plus ancien jour incomplet', () {
    final dashboard = dashboardOf(
      series: [
        barOf('2026-10-23', unscored: 2),
        barOf('2026-10-21'),
        barOf('2026-10-22', unscored: 1),
      ],
    );
    expect(dashboard.firstUnscoredDay(), '2026-10-22');
    expect(dashboard.firstUnscoredDay(knownHole: '2026-10-02'), '2026-10-22');
  });

  test('tout est pointé : aucun jour', () {
    expect(
      dashboardOf(
        series: [barOf('2026-10-21')],
      ).firstUnscoredDay(knownHole: '2026-10-21'),
      isNull,
    );
  });

  test(
    'mois par mois : le trou connu, s\'il est du premier mois incomplet',
    () {
      final dashboard = dashboardOf(
        granularity: HrAttendanceGranularity.month,
        series: [barOf('2026-09', unscored: 4), barOf('2026-10', unscored: 1)],
      );
      expect(dashboard.firstUnscoredDay(knownHole: '2026-09-11'), '2026-09-11');
      expect(dashboard.firstUnscoredDay(knownHole: '2026-10-21'), isNull);
      expect(dashboard.firstUnscoredDay(), isNull);
    },
  );
}
