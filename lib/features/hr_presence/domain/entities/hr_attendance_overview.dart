import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_recap.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

/// Une semaine de la tendance, commencée le lundi [weekStart].
class HrAttendanceWeek extends Equatable {
  final String weekStart;
  final int scored;
  final int? presenceRatePct;
  final int? punctualityPct;

  const HrAttendanceWeek({
    required this.weekStart,
    required this.scored,
    required this.presenceRatePct,
    required this.punctualityPct,
  });

  @override
  List<Object?> get props => [
    weekStart,
    scored,
    presenceRatePct,
    punctualityPct,
  ];
}

/// Une catégorie du personnel sur le mois en cours.
class HrAttendanceCategory extends Equatable {
  /// `null` : une catégorie que ce poste ne connaît pas.
  final StaffCategory? category;
  final int staffCount;
  final int? presenceRatePct;
  final int? punctualityPct;

  const HrAttendanceCategory({
    required this.category,
    required this.staffCount,
    required this.presenceRatePct,
    required this.punctualityPct,
  });

  @override
  List<Object?> get props => [
    category,
    staffCount,
    presenceRatePct,
    punctualityPct,
  ];
}

/// Un agent et un nombre : ses absences non justifiées, ou ses retards.
class HrAttendanceAgentCount extends Equatable {
  final String staffMemberId;
  final int count;

  const HrAttendanceAgentCount({
    required this.staffMemberId,
    required this.count,
  });

  @override
  List<Object?> get props => [staffMemberId, count];
}

/// Ce qui reste à régler sur le mois en cours. Les agents pas encore pointés
/// **ce matin** n'y sont pas : ils se lisent toujours au registre de la
/// tablette.
class HrAttendanceTodo extends Equatable {
  /// Absences non justifiées « répétées » : trois dans le mois.
  static const int repeatedAbsences = 3;

  /// Retards « fréquents » : trois dans le mois.
  static const int frequentLateness = 3;

  final List<HrAttendanceAgentCount> unjustifiedAbsences;
  final List<HrAttendanceAgentCount> frequentLate;

  /// Jours-agent non pointés avant aujourd'hui, et le premier de ces jours.
  final int unscoredBefore;
  final String? firstUnscoredDate;

  const HrAttendanceTodo({
    required this.unjustifiedAbsences,
    required this.frequentLate,
    required this.unscoredBefore,
    required this.firstUnscoredDate,
  });

  static const HrAttendanceTodo none = HrAttendanceTodo(
    unjustifiedAbsences: [],
    frequentLate: [],
    unscoredBefore: 0,
    firstUnscoredDate: null,
  );

  int get unjustifiedTotal =>
      unjustifiedAbsences.fold(0, (sum, agent) => sum + agent.count);

  List<HrAttendanceAgentCount> get repeated => [
    for (final agent in unjustifiedAbsences)
      if (agent.count >= repeatedAbsences) agent,
  ];

  @override
  List<Object?> get props => [
    unjustifiedAbsences,
    frequentLate,
    unscoredBefore,
    firstUnscoredDate,
  ];
}

/// La retenue d'absence d'une devise, ou d'un agent dans sa devise.
class HrAttendanceDeduction extends Equatable {
  /// `null` pour le total d'une devise.
  final String? staffMemberId;
  final String currency;
  final int absenceDeductionInCents;

  const HrAttendanceDeduction({
    this.staffMemberId,
    required this.currency,
    required this.absenceDeductionInCents,
  });

  @override
  List<Object?> get props => [staffMemberId, currency, absenceDeductionInCents];
}

/// L'effet des absences sur la paie du mois en cours, devise par devise :
/// jamais deux devises additionnées.
class HrAttendancePayEffect extends Equatable {
  /// Agents montrés par devise.
  static const int topSize = 3;

  final String month;

  /// La retenue d'absence est-elle active à l'école ?
  final bool deductionEnabled;
  final HrRecapPayrollStatus payrollStatus;
  final List<HrAttendanceDeduction> totals;
  final List<HrAttendanceDeduction> top;

  const HrAttendancePayEffect({
    required this.month,
    required this.deductionEnabled,
    required this.payrollStatus,
    required this.totals,
    required this.top,
  });

  bool get hasDeduction =>
      totals.any((total) => total.absenceDeductionInCents > 0);

  @override
  List<Object?> get props => [
    month,
    deductionEnabled,
    payrollStatus,
    totals,
    top,
  ];
}

/// Les cartes du tableau de bord qui ne suivent pas la période choisie
/// (`GET /hr/attendance-stats/overview`).
class HrAttendanceOverview extends Equatable {
  /// Une tendance se lit à partir de deux semaines pointées.
  static const int minTrendWeeks = 2;
  static const int trendWeeks = 8;

  /// `AAAA-MM-JJ`.
  final String date;
  final bool classDay;
  final List<HrAttendanceWeek> trend;
  final List<HrAttendanceCategory> categories;
  final HrAttendanceTodo todo;

  /// `null` pour qui ne voit pas la paie.
  final HrAttendancePayEffect? payEffect;
  final DateTime? situationAt;
  final HrPresenceSource source;

  const HrAttendanceOverview({
    required this.date,
    required this.classDay,
    required this.trend,
    required this.categories,
    required this.todo,
    required this.payEffect,
    this.situationAt,
    this.source = HrPresenceSource.server,
  });

  String get month => date.substring(0, 7);

  /// Assez de semaines pointées pour une tendance ?
  bool get hasTrend =>
      trend.where((week) => week.scored > 0).length >= minTrendWeeks;

  @override
  List<Object?> get props => [
    date,
    classDay,
    trend,
    categories,
    todo,
    payEffect,
    situationAt,
    source,
  ];
}
