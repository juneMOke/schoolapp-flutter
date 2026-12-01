import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Source du type « Nouvel / Ancien élève » de l'école (R9, réglage D4).
enum FormerStudentSource {
  checkbox('CHECKBOX'),
  reenrollmentModule('REENROLLMENT_MODULE');

  final String wire;
  const FormerStudentSource(this.wire);

  static FormerStudentSource? fromWire(String? value) {
    for (final s in values) {
      if (s.wire == value) return s;
    }
    return null;
  }
}

/// Effectif de l'année, désactivés compris (R27).
class HeadcountSummary extends Equatable {
  final int total;
  final int deactivated;

  const HeadcountSummary({required this.total, required this.deactivated});

  @override
  List<Object?> get props => [total, deactivated];
}

/// Nouveaux et anciens élèves de la fenêtre, et d'où vient « ancien »
/// (TDB-01).
class NewVsFormer extends Equatable {
  final int newStudents;
  final int formerStudents;
  final FormerStudentSource? source;

  const NewVsFormer({
    required this.newStudents,
    required this.formerStudents,
    required this.source,
  });

  @override
  List<Object?> get props => [newStudents, formerStudents, source];
}

/// Élèves de l'année précédente qui doivent encore (R30). Absent sans le
/// droit de lire les créances, sans année N-1, ou en mode « case ».
class ArrearsAlert extends Equatable {
  final int count;
  final MoneyBag totals;

  const ArrearsAlert({required this.count, required this.totals});

  @override
  List<Object?> get props => [count, totals];
}

/// Les compteurs des encarts (R30). Les zéros sont servis : l'écran masque.
class EnrollmentAlerts extends Equatable {
  final int incompleteDossiers;
  final int pendingPreEnrollments;
  final int deactivated;
  final ArrearsAlert? withArrears;

  const EnrollmentAlerts({
    required this.incompleteDossiers,
    required this.pendingPreEnrollments,
    required this.deactivated,
    this.withArrears,
  });

  @override
  List<Object?> get props => [
    incompleteDossiers,
    pendingPreEnrollments,
    deactivated,
    withArrears,
  ];
}

/// Suivi de la réinscription (R31), seulement avec le module Réinscription.
/// `pending` vaut avant la date, `notReenrolled` après : l'un des deux est 0.
class ReenrollmentProgress extends Equatable {
  final String previousAcademicYearId;
  final String previousAcademicYearName;
  final int expected;
  final int reenrolled;
  final int pending;
  final int notReenrolled;
  final int adjourned;
  final int ratePercent;

  /// `yyyy-MM-dd`, jour de Kinshasa.
  final String? deadline;
  final bool deadlinePassed;

  const ReenrollmentProgress({
    required this.previousAcademicYearId,
    required this.previousAcademicYearName,
    required this.expected,
    required this.reenrolled,
    required this.pending,
    required this.notReenrolled,
    required this.adjourned,
    required this.ratePercent,
    this.deadline,
    this.deadlinePassed = false,
  });

  @override
  List<Object?> get props => [
    previousAcademicYearId,
    previousAcademicYearName,
    expected,
    reenrolled,
    pending,
    notReenrolled,
    adjourned,
    ratePercent,
    deadline,
    deadlinePassed,
  ];
}
