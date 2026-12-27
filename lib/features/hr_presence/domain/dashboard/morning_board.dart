import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/presence/domain/presence_schedule.dart';
import 'package:school_app_flutter/core/presence/domain/presence_status.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_day_register.dart';

/// « Ce matin » : qui est là, qui manque, lu au registre de la tablette —
/// jamais au serveur, qui ignore les pointages encore en file.
///
/// Un agent sans contrat ce jour-là n'est pas attendu : il ne compte que s'il
/// a été pointé à la main. Sinon une embauche à venir resterait « pas encore
/// là » tous les matins.
class MorningBoard extends Equatable {
  /// Lignes « Pas encore là » montrées avant « et {n} autres ».
  static const int shownWaiting = 4;

  /// `AAAA-MM-JJ`.
  final String day;
  final PresenceSchedule schedule;

  /// Dans l'ordre du registre.
  final List<StaffDayRow> rows;

  const MorningBoard({
    required this.day,
    required this.schedule,
    required this.rows,
  });

  factory MorningBoard.of(
    StaffAttendanceSnapshot snapshot, {
    required String day,
  }) => MorningBoard(
    day: day,
    schedule: snapshot.settings,
    rows: [
      for (final row in StaffDayRegister.build(
        snapshot,
        day: day,
        query: StaffDayQuery.none,
      ).all)
        if (row.hasContract || row.status.isMarked) row,
    ],
  );

  List<StaffDayRow> _where(PresenceStatus status) => [
    for (final row in rows)
      if (row.status == status) row,
  ];

  int count(PresenceStatus status) =>
      rows.where((row) => row.status == status).length;

  int get expected => rows.length;

  /// À l'heure et en retard.
  int get arrived => rows.where((row) => row.status.hasArrival).length;

  bool get anyMarked => rows.any((row) => row.status.isMarked);

  List<StaffDayRow> get waiting => _where(PresenceStatus.none);

  List<StaffDayRow> get late => _where(PresenceStatus.late);

  @override
  List<Object?> get props => [day, schedule, rows];
}
