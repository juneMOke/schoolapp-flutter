import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_presence_source.dart';
import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/hr_presence/domain/entities/hr_attendance_agent.dart';

/// Le statut de la paie du mois, au regard du récapitulatif : « prévu »
/// tant qu'elle n'est pas validée, « figé » ensuite.
enum HrRecapPayrollStatus {
  /// Aucune paie encore ouverte pour ce mois.
  none,
  draft,
  submitted,
  validated;

  static HrRecapPayrollStatus fromWire(String? wire) => switch (wire) {
    'DRAFT' => draft,
    'SUBMITTED' => submitted,
    'VALIDATED' => validated,
    _ => none,
  };
}

/// Ce que la paie du mois donne pour un agent, calculé par le moteur du
/// livre (formule 3) : sur le Pointage en direct d'un mois ouvert, sur son
/// résumé une fois clos, sur les lignes figées d'une paie validée. Centimes,
/// dans la devise du contrat en vigueur.
class HrAttendanceRecapPay extends Equatable {
  final String currency;
  final int baseInCents;

  /// Brut prévu : base + heures sup. + allocations familiales.
  final int grossInCents;

  /// `base ÷ J` arrondi, pour l'affichage « 2 j × 21,82 $ » ; seule la
  /// retenue fait foi. `null` pour un vacataire à l'heure.
  final int? dailyRateInCents;

  /// La retenue d'absence, arrondie une seule fois ; `null` pour un
  /// vacataire à l'heure.
  final int? absenceDeductionInCents;
  final int grossAfterAbsenceInCents;

  /// Vacataire à l'heure seulement : sa base est minutes × ce taux.
  final int? hourlyRateInCents;

  const HrAttendanceRecapPay({
    required this.currency,
    required this.baseInCents,
    required this.grossInCents,
    required this.grossAfterAbsenceInCents,
    this.dailyRateInCents,
    this.absenceDeductionInCents,
    this.hourlyRateInCents,
  });

  bool get isHourly => hourlyRateInCents != null;

  @override
  List<Object?> get props => [
    currency,
    baseInCents,
    grossInCents,
    dailyRateInCents,
    absenceDeductionInCents,
    grossAfterAbsenceInCents,
    hourlyRateInCents,
  ];
}

/// Les totaux d'argent d'une devise : jamais deux devises additionnées.
class HrAttendanceRecapAmount extends Equatable {
  final String currency;

  /// Les heures de vacation × taux, à l'ancienne.
  final int hoursInCents;
  final int baseInCents;
  final int grossInCents;
  final int absenceDeductionInCents;
  final int grossAfterAbsenceInCents;

  const HrAttendanceRecapAmount({
    required this.currency,
    this.hoursInCents = 0,
    this.baseInCents = 0,
    this.grossInCents = 0,
    this.absenceDeductionInCents = 0,
    this.grossAfterAbsenceInCents = 0,
  });

  Money get hours => Money(hoursInCents, currency);

  @override
  List<Object?> get props => [
    currency,
    hoursInCents,
    baseInCents,
    grossInCents,
    absenceDeductionInCents,
    grossAfterAbsenceInCents,
  ];
}

/// Une ligne du récapitulatif : les totaux du mois d'un agent.
class HrAttendanceRecapRow extends Equatable {
  final HrAttendanceAgent agent;
  final int classDays;
  final int presences;
  final int late;
  final int lateMinutes;
  final int justifiedAbsences;
  final int unjustifiedAbsences;

  /// Jours de classe attendus et non pointés — jamais pour un vacataire à
  /// l'heure (D2).
  final int unscored;
  final int workedMinutes;

  /// Minutes prestées × taux horaire du contrat, dans sa devise. `null` sans
  /// `hr.pay.read`, ou pour un agent qui n'est pas payé à l'heure.
  final Money? amount;

  /// Sa paie du mois ; `null` sans `hr.pay.read`, ou sans ligne de paie.
  final HrAttendanceRecapPay? pay;

  const HrAttendanceRecapRow({
    required this.agent,
    required this.classDays,
    required this.presences,
    required this.late,
    required this.lateMinutes,
    required this.justifiedAbsences,
    required this.unjustifiedAbsences,
    required this.unscored,
    required this.workedMinutes,
    required this.amount,
    this.pay,
  });

  @override
  List<Object?> get props => [
    pay,
    agent,
    classDays,
    presences,
    late,
    lateMinutes,
    justifiedAbsences,
    unjustifiedAbsences,
    unscored,
    workedMinutes,
    amount,
  ];
}

/// Un jour de classe où des agents attendus restent sans pointage.
class HrAttendanceUnscoredDay extends Equatable {
  /// `AAAA-MM-JJ`.
  final String date;
  final int staffCount;

  const HrAttendanceUnscoredDay({required this.date, required this.staffCount});

  @override
  List<Object?> get props => [date, staffCount];
}

/// Une absence non justifiée du mois, à justifier ou à retenir.
class HrAttendanceUnjustifiedDay extends Equatable {
  final String staffMemberId;

  /// `AAAA-MM-JJ`.
  final String date;
  final String? currency;

  /// Faux : un samedi ou un jour fermé — hors des taux, mais retenu.
  final bool classDay;

  /// Base ÷ J arrondie, à titre **indicatif** : la retenue d'un agent se
  /// calcule en une seule division, seul son total fait foi. `null` sans
  /// `hr.pay.read`.
  final int? deductionInCents;

  const HrAttendanceUnjustifiedDay({
    required this.staffMemberId,
    required this.date,
    this.currency,
    this.deductionInCents,
    this.classDay = true,
  });

  @override
  List<Object?> get props => [
    staffMemberId,
    date,
    currency,
    deductionInCents,
    classDay,
  ];
}

/// Les totaux du bandeau du récapitulatif.
class HrAttendanceRecapTotals extends Equatable {
  /// Sur les jours pointés, comme les trois autres écrans (U1) ; `null` sans
  /// pointage.
  final int? presenceRatePct;
  final int workedMinutes;
  final int unjustifiedAbsences;
  final int lateMinutes;

  /// Une entrée par devise ; `null` sans `hr.pay.read` — l'écran masque alors
  /// les tuiles et les colonnes d'argent.
  final List<HrAttendanceRecapAmount>? amounts;

  const HrAttendanceRecapTotals({
    required this.presenceRatePct,
    required this.workedMinutes,
    required this.unjustifiedAbsences,
    required this.amounts,
    this.lateMinutes = 0,
  });

  /// Le montant des heures de vacation, par devise : celles qui en ont.
  List<Money>? get hourAmounts => amounts == null
      ? null
      : [
          for (final amount in amounts!)
            if (amount.hoursInCents > 0) amount.hours,
        ];

  @override
  List<Object?> get props => [
    presenceRatePct,
    workedMinutes,
    unjustifiedAbsences,
    amounts,
    lateMinutes,
  ];
}

/// Le récapitulatif d'un mois pour la paie
/// (`GET /hr/attendance-stats/recap?month=`).
///
/// La clôture n'est qu'un verrou : rien n'est transmis, la Paie lit le
/// résumé du mois clos (E4). La direction peut rouvrir un mois clos tant que
/// sa paie n'est pas validée.
class HrAttendanceRecap extends Equatable {
  /// `AAAA-MM`.
  final String month;
  final int classDays;

  /// Mois en cours : compté jusqu'à aujourd'hui.
  final bool toDate;
  final bool closed;

  /// Instant ISO-8601 de la clôture.
  final String? closedAt;
  final String? closedBy;

  /// Mois fini et compte autorisé à clore (`hr.attendance.manage`).
  final bool closable;

  /// Le geste `REOPEN_MONTH` serait accepté : mois clos, de l'année en
  /// cours, paie pas validée, compte autorisé (`hr.attendance.reopen`).
  final bool reopenable;

  /// La retenue d'absence est active pour l'école (réglage en vigueur).
  final bool absenceDeductionEnabled;

  /// J, les jours ouvrés du mois : le diviseur de la retenue.
  final int workingDays;
  final HrRecapPayrollStatus payrollStatus;

  /// Jours-agent attendus et non pointés.
  final int unscored;
  final HrAttendanceRecapTotals totals;
  final List<HrAttendanceRecapRow> staff;

  /// Les jours à compléter, puis les absences à trancher, dans l'ordre.
  final List<HrAttendanceUnscoredDay> unscoredDays;
  final List<HrAttendanceUnjustifiedDay> unjustifiedDays;

  /// Le dernier jour de classe du mois : il se clôt à partir de ce jour.
  /// `null` d'un serveur qui ne le dit pas encore, ou hors année scolaire.
  final String? closableFrom;
  final HrPresenceSource source;

  const HrAttendanceRecap({
    required this.month,
    required this.classDays,
    required this.toDate,
    required this.closed,
    this.closedAt,
    this.closedBy,
    required this.closable,
    this.reopenable = false,
    this.absenceDeductionEnabled = false,
    this.workingDays = 0,
    this.payrollStatus = HrRecapPayrollStatus.none,
    required this.unscored,
    required this.totals,
    required this.staff,
    this.unscoredDays = const [],
    this.unjustifiedDays = const [],
    this.closableFrom,
    this.source = HrPresenceSource.server,
  });

  /// L'argent du mois, pour qui lit la paie : les lignes le portent. Pas
  /// `totals.amounts`, qu'un serveur d'avant la paie au mois M sert encore
  /// pour les seules heures.
  bool get hasPay => staff.any((row) => row.pay != null);

  /// La retenue d'absence se montre-t-elle (colonne, filtre) ?
  bool get showsDeduction => hasPay && absenceDeductionEnabled;

  @override
  List<Object?> get props => [
    month,
    classDays,
    toDate,
    closed,
    closedAt,
    closedBy,
    closable,
    reopenable,
    absenceDeductionEnabled,
    workingDays,
    payrollStatus,
    unscored,
    totals,
    staff,
    unscoredDays,
    unjustifiedDays,
    closableFrom,
    source,
  ];
}
