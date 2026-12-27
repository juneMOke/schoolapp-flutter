import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/presence/domain/clock_time.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_enums.dart';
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

  /// La date a changé, registre ouvert : il montre maintenant
  /// [StaffAttendanceNotice.day], et le geste n'a rien écrit.
  dayChanged,

  /// « Annuler » a remis le pointage, pas sa pièce jointe.
  attachmentLost,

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

  /// `YYYY-MM-DD`.
  final String? day;
  final int seq;

  /// L'heure d'arrivée posée, quand il y en a une.
  final ClockTime? time;

  /// Le retard posé, en minutes.
  final int? lateMinutes;

  /// Le motif posé avec l'absence, ou par « Justifier ».
  final StaffAbsenceReason? reason;

  /// Un vacataire à l'heure : son absence ne se retient pas sur la paie.
  final bool isHourly;

  /// Les pointages tels qu'ils étaient avant le geste : « Annuler » les
  /// remet. Vide : le geste ne s'annule pas.
  final List<StaffAttendanceRecord> before;

  /// La pièce que le geste emporte avec le motif, gardée pour « Annuler ».
  final HeldStaffAttendanceDocument? held;

  const StaffAttendanceNotice(
    this.kind, {
    this.name,
    this.count,
    this.month,
    this.day,
    this.seq = 0,
    this.time,
    this.lateMinutes,
    this.reason,
    this.isHourly = false,
    this.before = const [],
    this.held,
  });

  StaffAttendanceNotice withSeq(int value) => _copy(seq: value);

  StaffAttendanceNotice holding(HeldStaffAttendanceDocument document) =>
      _copy(held: document);

  StaffAttendanceNotice _copy({int? seq, HeldStaffAttendanceDocument? held}) =>
      StaffAttendanceNotice(
        kind,
        name: name,
        count: count,
        month: month,
        day: day,
        seq: seq ?? this.seq,
        time: time,
        lateMinutes: lateMinutes,
        reason: reason,
        isHourly: isHourly,
        before: before,
        held: held ?? this.held,
      );

  @override
  List<Object?> get props => [
    kind,
    name,
    count,
    month,
    day,
    seq,
    time,
    lateMinutes,
    reason,
    isHourly,
    before,
  ];
}
