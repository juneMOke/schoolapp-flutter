import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';

/// Une case du calendrier de présence : un agent, un jour de classe.
enum HrAttendanceCell {
  present('PRESENT'),
  late('RETARD'),
  absentJustified('ABSENT_JUSTIFIED'),
  absentUnjustified('ABSENT_UNJUSTIFIED'),

  /// Sous contrat et non pointé.
  none('NONE'),

  /// Hors contrat ce jour-là : rien n'était attendu.
  off('OFF');

  const HrAttendanceCell(this.wire);

  final String wire;

  /// Une valeur inconnue se lit « non pointé » : la case n'affirme rien.
  static HrAttendanceCell fromWire(String? value) {
    for (final cell in values) {
      if (cell.wire == value) return cell;
    }
    return none;
  }
}

/// Une ligne du calendrier : l'agent et une case par jour de
/// [HrAttendanceCalendar.days], dans le même ordre.
class HrAttendanceCalendarRow extends Equatable {
  final HrAttendanceAgent agent;
  final List<HrAttendanceCell> cells;

  const HrAttendanceCalendarRow({required this.agent, required this.cells});

  @override
  List<Object?> get props => [agent, cells];
}

/// Le calendrier de présence d'une période de 31 jours civils au plus : les
/// agents de A à Z, les jours de classe arrivés en colonnes.
class HrAttendanceCalendar extends Equatable {
  /// Au-delà, pas de calendrier : les cases ne se liraient plus.
  static const int maxDays = 31;

  /// `AAAA-MM-JJ`.
  final List<String> days;
  final List<HrAttendanceCalendarRow> staff;

  const HrAttendanceCalendar({required this.days, required this.staff});

  @override
  List<Object?> get props => [days, staff];
}
