import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_kpis.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_math.dart';

/// Ce que des pointages comptent sur des jours de classe : un agent sur un
/// mois, toute l'école sur un jour, ou le total d'une période. La même somme
/// que `AttendanceTally` du serveur, tenue par les vecteurs partagés.
///
/// Les taux ne portent que sur les jours **pointés** (U1) : un jour non pointé
/// n'est ni une présence ni une absence.
class PresenceTally extends Equatable {
  /// Jours de classe couverts par un contrat, payé à l'heure compris.
  final int contractDays;

  /// Jours de classe où l'agent était attendu : sous contrat, et pas payé à
  /// l'heure.
  final int dueDays;
  final int present;
  final int late;
  final int lateMinutes;
  final int justifiedAbsences;
  final int unjustifiedAbsences;

  /// Jours attendus restés sans pointage ; jamais un vacataire à l'heure.
  final int unscored;

  /// Vacataires à l'heure sous contrat et non pointés : le graphique les
  /// hachure, la tuile ne les compte pas.
  final int hourlyUnscored;
  final int workedMinutes;

  const PresenceTally({
    this.contractDays = 0,
    this.dueDays = 0,
    this.present = 0,
    this.late = 0,
    this.lateMinutes = 0,
    this.justifiedAbsences = 0,
    this.unjustifiedAbsences = 0,
    this.unscored = 0,
    this.hourlyUnscored = 0,
    this.workedMinutes = 0,
  });

  static const PresenceTally empty = PresenceTally();

  static PresenceTally sum(Iterable<PresenceTally> tallies) =>
      tallies.fold(empty, (total, tally) => total + tally);

  PresenceTally operator +(PresenceTally other) => PresenceTally(
    contractDays: contractDays + other.contractDays,
    dueDays: dueDays + other.dueDays,
    present: present + other.present,
    late: late + other.late,
    lateMinutes: lateMinutes + other.lateMinutes,
    justifiedAbsences: justifiedAbsences + other.justifiedAbsences,
    unjustifiedAbsences: unjustifiedAbsences + other.unjustifiedAbsences,
    unscored: unscored + other.unscored,
    hourlyUnscored: hourlyUnscored + other.hourlyUnscored,
    workedMinutes: workedMinutes + other.workedMinutes,
  );

  /// Venu, à l'heure ou en retard.
  int get presences => present + late;

  int get absences => justifiedAbsences + unjustifiedAbsences;

  int get scored => presences + absences;

  /// L'agent compte-t-il sur la période ? Sous contrat un jour de classe, ou
  /// pointé au moins une fois.
  bool get concernsTheAgent => contractDays > 0 || scored > 0;

  int? get presenceRatePct => percent(presences, scored);

  /// Le complément du taux de présence, pas un second arrondi : les deux font
  /// toujours 100 %.
  int? get absenceRatePct {
    final presence = presenceRatePct;
    return presence == null ? null : 100 - presence;
  }

  int? get lateRatePct => percent(late, scored);

  /// La part des venues à l'heure.
  int? get punctualityPct => percent(present, presences);

  /// `part ÷ whole` en %, demi vers le haut ; `null` sans rien à compter.
  static int? percent(int part, int whole) =>
      whole == 0 ? null : PayrollMath.roundDiv(100 * part, whole);

  HrAttendanceKpis get kpis => HrAttendanceKpis(
    scored: scored,
    presences: presences,
    presenceRatePct: presenceRatePct,
    absenceRatePct: absenceRatePct,
    late: late,
    lateRatePct: lateRatePct,
    lateMinutes: lateMinutes,
    punctualityPct: punctualityPct,
    justifiedAbsences: justifiedAbsences,
    unjustifiedAbsences: unjustifiedAbsences,
    unscored: unscored,
    workedMinutes: workedMinutes,
  );

  @override
  List<Object?> get props => [
    contractDays,
    dueDays,
    present,
    late,
    lateMinutes,
    justifiedAbsences,
    unjustifiedAbsences,
    unscored,
    hourlyUnscored,
    workedMinutes,
  ];
}
