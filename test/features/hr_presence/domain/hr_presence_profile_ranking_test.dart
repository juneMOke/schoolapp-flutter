import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_profiles.dart';
import 'package:school_app_flutter/features/hr_presence/domain/services/hr_presence_profile_ranking.dart';

import '../hr_presence_builders.dart';

void main() {
  List<String> ids(List<HrAttendanceProfileRow> rows) => [
    for (final row in rows) row.agent.staffMemberId,
  ];

  test('à surveiller : une absence non justifiée ou trois retards ; les plus '
      'graves d\'abord', () {
    final rows = [
      profileRow('two-late', lastName: 'A', lateCount: 2, lateMinutes: 90),
      profileRow('justified', lastName: 'B', justified: 4),
      profileRow('late-short', lastName: 'C', lateCount: 3, lateMinutes: 10),
      profileRow('late-long', lastName: 'D', lateCount: 3, lateMinutes: 40),
      profileRow('one', lastName: 'F', unjustified: 1),
      profileRow('one-first', lastName: 'E', unjustified: 1),
      profileRow('one-late', lastName: 'G', unjustified: 1, lateCount: 1),
      profileRow('two', lastName: 'H', unjustified: 2),
    ];
    expect(ids(HrPresenceProfileRanking.watched(rows)), [
      'two',
      'one-late',
      'one-first',
      'one',
      'late-long',
      'late-short',
    ]);
  });

  test('les tris : à égalité l\'alphabet, sans taux en dernier', () {
    final rows = [
      profileRow('c', lastName: 'KALALA', presence: 90, lateCount: 1),
      profileRow('a', lastName: 'BOKELE', presence: null),
      profileRow('b', lastName: 'ILUNGA', presence: 90, unjustified: 1),
      profileRow('d', lastName: 'MBUYI', presence: 70, justified: 1),
    ];
    List<String> sorted(HrProfileSort sort, bool ascending) =>
        ids(HrPresenceProfileRanking.sorted(rows, sort, ascending: ascending));
    expect(sorted(HrProfileSort.name, true), ['a', 'b', 'c', 'd']);
    expect(sorted(HrProfileSort.name, false), ['d', 'c', 'b', 'a']);
    expect(sorted(HrProfileSort.rate, true), ['d', 'b', 'c', 'a']);
    expect(sorted(HrProfileSort.rate, false), ['b', 'c', 'd', 'a']);
    expect(sorted(HrProfileSort.late, false), ['c', 'a', 'b', 'd']);
    // Une absence chacun : la non justifiée passe devant.
    expect(sorted(HrProfileSort.absences, false), ['b', 'd', 'a', 'c']);
  });

  test('les bandes de l\'année', () {
    expect(HrPresenceBand.of(100), HrPresenceBand.high);
    expect(HrPresenceBand.of(97), HrPresenceBand.high);
    expect(HrPresenceBand.of(96), HrPresenceBand.good);
    expect(HrPresenceBand.of(90), HrPresenceBand.good);
    expect(HrPresenceBand.of(89), HrPresenceBand.fair);
    expect(HrPresenceBand.of(80), HrPresenceBand.fair);
    expect(HrPresenceBand.of(79), HrPresenceBand.low);
    expect(HrPresenceBand.of(0), HrPresenceBand.low);
  });
}
