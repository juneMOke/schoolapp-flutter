import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_record.dart';

/// Ce qu'un geste du Pointage annonce à l'écran (un toast), sans texte : les
/// libellés sont l'affaire de la vue.
enum StaffAttendanceNoticeKind {
  /// Une arrivée à l'heure, en retard, ou une absence : le statut posé sur
  /// [StaffAttendanceNotice.name].
  markedPresent,
  markedLate,
  markedAbsent,

  /// Pointage en masse : [StaffAttendanceNotice.count] agents marqués
  /// présents.
  remainingMarked,

  /// Pointage en masse : [StaffAttendanceNotice.count] agents marqués
  /// absents.
  remainingMarkedAbsent,

  /// Un statut effacé : [StaffAttendanceNotice.name] remis à pointer.
  cleared,
  justified,
  justificationRemoved,
  settingsSaved,
  reportValidated,
  reportReopened,

  /// Un geste refusé sur un jour validé : rouvrir d'abord.
  dayFrozen,

  /// Un geste refusé sur un mois clos.
  monthFrozen,

  /// [StaffAttendanceNotice.month] clos.
  monthClosed,

  /// [StaffAttendanceNotice.month] rouvert.
  monthReopened,

  /// L'écriture locale a échoué (base, session).
  writeFailed,

  /// Un geste d'écriture sans `hr.attendance.write` : jamais mis en file (il
  /// y attendrait un droit que le compte n'a pas).
  forbidden,
}

/// Un toast à montrer. [seq] distingue deux annonces identiques successives.
class StaffAttendanceNotice extends Equatable {
  final StaffAttendanceNoticeKind kind;
  final String? name;
  final int? count;

  /// `YYYY-MM`.
  final String? month;
  final int seq;

  /// L'heure d'arrivée posée, quand il y en a une.
  final ClockTime? time;

  /// Les pointages tels qu'ils étaient avant le geste : « Annuler » les
  /// remet. Vide : le geste ne s'annule pas.
  final List<StaffAttendanceRecord> before;

  const StaffAttendanceNotice(
    this.kind, {
    this.name,
    this.count,
    this.month,
    this.seq = 0,
    this.time,
    this.before = const [],
  });

  StaffAttendanceNotice withSeq(int value) => StaffAttendanceNotice(
    kind,
    name: name,
    count: count,
    month: month,
    seq: value,
    time: time,
    before: before,
  );

  @override
  List<Object?> get props => [kind, name, count, month, seq, time, before];
}
