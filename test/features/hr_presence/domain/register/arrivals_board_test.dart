import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/hr_presence/domain/register/arrivals_board.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_settings.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';

import '../../../staff/staff_builders.dart';

const _day = '2026-09-04';

StaffAttendanceRecord _record(
  String id,
  PresenceStatus status, [
  String? arrival,
]) => StaffAttendanceRecord(
  id: 'r-$id',
  staffMemberId: id,
  workDate: _day,
  status: status,
  arrival: ClockTime.tryParse(arrival),
);

ArrivalsBoard _board(
  List<StaffAttendanceRecord> records, {
  StaffDayQuery query = StaffDayQuery.none,
}) {
  final snapshot = StaffAttendanceSnapshot(
    members: [
      for (final id in ['a', 'b', 'c', 'd', 'e'])
        member(id, contracts: [period(StaffContractKind.permanent)]),
    ],
    records: {
      for (final record in records) record.staffMemberId: {_day: record},
    },
    locks: const {},
    settings: StaffAttendanceSettings.defaults,
    hasEverSynced: true,
  );
  return ArrivalsBoard.of(
    StaffDayRegister.build(snapshot, day: _day, query: query),
    query: query,
    schedule: snapshot.settings,
  );
}

List<String> _ids(List<StaffDayRow> rows) => [
  for (final row in rows) row.member.id,
];

void main() {
  test('à pointer, trois moments par heure, absents', () {
    final board = _board([
      _record('a', PresenceStatus.present, '07:40'),
      _record('b', PresenceStatus.present, '07:14'),
      _record('c', PresenceStatus.late, '07:41'),
      _record('d', PresenceStatus.absent),
    ]);
    expect(_ids(board.toMark), ['e']);
    expect(_ids(board.absents), ['d']);
    expect(
      [
        for (final group in board.arrivals) (group.moment, _ids(group.rows)),
      ].toString(),
      [
        (ArrivalMoment.beforeStart, ['b']),
        (ArrivalMoment.tolerated, ['a']),
        (ArrivalMoment.late, ['c']),
      ].toString(),
    );
    expect(board.arrivedCount, 3);
  });

  test('l\'heure de début pile est « avant » ; même minute : même ordre', () {
    final board = _board([
      _record('b', PresenceStatus.present, '07:30'),
      _record('a', PresenceStatus.present, '07:30'),
    ]);
    expect(board.arrivals.single.moment, ArrivalMoment.beforeStart);
    expect(_ids(board.arrivals.single.rows), ['a', 'b']);
  });

  test('un retard d\'un ancien réglage reste un retard', () {
    final board = _board([_record('a', PresenceStatus.late, '07:35')]);
    expect(board.arrivals.single.moment, ArrivalMoment.late);
  });

  test('le filtre Statut de la liste ne vide pas la file', () {
    final board = _board([
      _record('a', PresenceStatus.absent),
    ], query: const StaffDayQuery(status: PresenceStatus.present));
    expect(board.toMark, hasLength(4));
    expect(board.absents, hasLength(1));
  });
}
