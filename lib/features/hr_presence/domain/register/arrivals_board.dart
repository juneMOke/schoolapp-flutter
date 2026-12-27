import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/core/presence/domain/presence_schedule.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';

/// Les trois moments d'une arrivée, dans l'ordre de la chronologie.
enum ArrivalMoment { beforeStart, tolerated, late }

/// Les arrivées d'un même moment, par heure.
typedef ArrivalGroup = ({ArrivalMoment moment, List<StaffDayRow> rows});

/// La file d'arrivée d'un jour : à pointer d'un côté, la chronologie des
/// arrivées et les absents de l'autre. Le filtre Statut n'y compte pas — les
/// trois listes **sont** les statuts.
class ArrivalsBoard extends Equatable {
  final List<StaffDayRow> toMark;
  final List<ArrivalGroup> arrivals;
  final List<StaffDayRow> absents;

  const ArrivalsBoard({
    required this.toMark,
    required this.arrivals,
    required this.absents,
  });

  factory ArrivalsBoard.of(
    StaffDayRegister register, {
    required StaffDayQuery query,
    required PresenceSchedule schedule,
  }) {
    final shown = [
      for (final row in register.all)
        if (query.withStatus(null).accepts(row)) row,
    ];
    final byMoment = <ArrivalMoment, List<StaffDayRow>>{};
    for (final row in shown) {
      if (!row.status.hasArrival) continue;
      (byMoment[momentOf(row, schedule)] ??= []).add(row);
    }
    return ArrivalsBoard(
      toMark: [
        for (final row in shown)
          if (row.status == PresenceStatus.none) row,
      ],
      arrivals: [
        for (final moment in ArrivalMoment.values)
          if (byMoment[moment] case final rows?)
            (moment: moment, rows: _byHour(rows)),
      ],
      absents: [
        for (final row in shown)
          if (row.status == PresenceStatus.absent) row,
      ],
    );
  }

  int get arrivedCount =>
      arrivals.fold(0, (count, group) => count + group.rows.length);

  /// Les arrivées et les absents, moins ceux que [hidden] retient encore.
  ArrivalsBoard without(bool Function(String memberId) hidden) => ArrivalsBoard(
    toMark: toMark,
    arrivals: [
      for (final group in arrivals)
        if (_keep(group.rows, hidden) case final rows when rows.isNotEmpty)
          (moment: group.moment, rows: rows),
    ],
    absents: _keep(absents, hidden),
  );

  static List<StaffDayRow> _keep(
    List<StaffDayRow> rows,
    bool Function(String memberId) hidden,
  ) => [
    for (final row in rows)
      if (!hidden(row.member.id)) row,
  ];

  bool get isEmpty => toMark.isEmpty && arrivals.isEmpty && absents.isEmpty;

  /// Le statut d'abord : un retard posé sous un ancien réglage reste un
  /// retard, même si la tolérance a grandi depuis.
  static ArrivalMoment momentOf(StaffDayRow row, PresenceSchedule schedule) {
    if (row.status == PresenceStatus.late) return ArrivalMoment.late;
    final arrival = row.record?.arrival;
    return arrival == null || arrival.isAfter(schedule.start)
        ? ArrivalMoment.tolerated
        : ArrivalMoment.beforeStart;
  }

  /// À la même minute, l'ordre du registre est gardé.
  static List<StaffDayRow> _byHour(List<StaffDayRow> rows) {
    ClockTime? at(StaffDayRow row) => row.record?.arrival;
    final indexed = rows.indexed.toList()
      ..sort((a, b) {
        final byHour = (at(a.$2)?.minutes ?? 0).compareTo(
          at(b.$2)?.minutes ?? 0,
        );
        return byHour != 0 ? byHour : a.$1.compareTo(b.$1);
      });
    return [for (final (_, row) in indexed) row];
  }

  @override
  List<Object?> get props => [toMark, arrivals, absents];
}
