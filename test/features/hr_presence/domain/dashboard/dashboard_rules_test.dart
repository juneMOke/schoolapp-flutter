import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/dashboard_todo.dart';
import 'package:school_app_flutter/features/hr_presence/domain/dashboard/morning_board.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_overview.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/trend_chart.dart';

import '../../presentation/hr_presence_dashboard_harness.dart';

void main() {
  const day = '2026-10-23';

  group('Ce matin', () {
    test('compte les arrivés, les retards, les absents et les attendus', () {
      final board = MorningBoard.of(
        registerOf(
          marks: {
            'a-1': markOf('a-1', PresenceStatus.late, at: '07:52', late: 22),
            'a-2': markOf('a-2', PresenceStatus.present, at: '07:20'),
          },
        ),
        day: day,
      );

      expect(board.arrived, 2);
      expect(board.expected, 3);
      expect(board.late.single.member.id, 'a-1');
      expect(board.waiting.single.member.id, 'a-3');
    });

    test('un agent sans contrat n\'est pas attendu, sauf s\'il est '
        'pointé', () {
      final members = [
        agentOf('a-1', 'Mwamba', 'Clarisse'),
        agentOf('a-2', 'Kalala', 'Didier', contract: false),
      ];
      expect(
        MorningBoard.of(registerOf(members: members), day: day).expected,
        1,
      );
      expect(
        MorningBoard.of(
          registerOf(
            members: members,
            marks: {'a-2': markOf('a-2', PresenceStatus.present, at: '07:20')},
          ),
          day: day,
        ).expected,
        2,
      );
    });
  });

  group('À traiter', () {
    HrAttendanceAgentCount count(String id, int count) =>
        HrAttendanceAgentCount(staffMemberId: id, count: count);

    test('les cinq lignes dans l\'ordre, deux alertes répétées au plus', () {
      final lines = DashboardTodo.lines(
        board: MorningBoard.of(registerOf(), day: day),
        todo: HrAttendanceTodo(
          unjustifiedAbsences: [
            count('a', 5),
            count('b', 4),
            count('c', 3),
            count('d', 1),
          ],
          frequentLate: [count('e', 3)],
          unscoredBefore: 7,
          firstUnscoredDate: '2026-10-02',
        ),
      );

      expect(lines, const [
        WaitingThisMorning(3),
        UnjustifiedThisMonth(13, ['a', 'b', 'c', 'd']),
        FrequentlyLate(['e']),
        UnscoredBefore(7, '2026-10-02'),
        RepeatedlyAbsent('a', 5),
        RepeatedlyAbsent('b', 4),
      ]);
    });

    test('rien à faire : aucune ligne', () {
      expect(DashboardTodo.lines(), isEmpty);
    });
  });

  group('Tendance', () {
    HrAttendanceWeek week(int scored, int? rate) => HrAttendanceWeek(
      weekStart: day,
      scored: scored,
      presenceRatePct: rate,
      punctualityPct: rate,
    );

    test('la moyenne pèse chaque semaine par ses pointages', () {
      expect(TrendChart.average([week(30, 90), week(10, 98)]), 92);
      expect(TrendChart.average([week(0, null)]), isNull);
    });

    test('l\'axe part de 70, ou de la dizaine sous le plus bas taux', () {
      expect(TrendChart.floorOf([week(1, 90)]), 70);
      expect(TrendChart.floorOf([week(1, 43)]), 40);
    });
  });
}
