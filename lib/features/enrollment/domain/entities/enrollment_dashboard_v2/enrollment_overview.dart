import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/enrollment_dashboard_v1.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// La vue d'ensemble du tableau de bord v2 (`/enrollment-stats/overview`,
/// contrat §2) : le bandeau, « À traiter » et l'effectif par classe, sur
/// l'année entière. Aucune période ne s'y applique.
class EnrollmentOverview extends Equatable {
  /// L'instant du calcul ; la date de la photo hors ligne.
  final DateTime situationAt;
  final String academicYearId;
  final String academicYearName;
  final FormerStudentSource? formerStudentSource;

  /// Faux ⇒ ni point, ni colonne, ni filtre Arriérés (décision 4, §6).
  final bool arrearsAvailable;
  final OverviewHeadcount headcount;
  final ToProcess toProcess;
  final EnrollmentClassesTable classes;

  /// Vrai quand la vue vient de la photo hors ligne et non du serveur.
  final bool fromCache;

  const EnrollmentOverview({
    required this.situationAt,
    required this.academicYearId,
    required this.academicYearName,
    required this.formerStudentSource,
    required this.arrearsAvailable,
    required this.headcount,
    required this.toProcess,
    required this.classes,
    this.fromCache = false,
  });

  EnrollmentOverview cached() => EnrollmentOverview(
    situationAt: situationAt,
    academicYearId: academicYearId,
    academicYearName: academicYearName,
    formerStudentSource: formerStudentSource,
    arrearsAvailable: arrearsAvailable,
    headcount: headcount,
    toProcess: toProcess,
    classes: classes,
    fromCache: true,
  );

  @override
  List<Object?> get props => [
    situationAt,
    academicYearId,
    formerStudentSource,
    arrearsAvailable,
    headcount,
    toProcess,
    classes,
    fromCache,
  ];
}

/// Le bandeau : effectif, répartition et complétude. Les pourcentages sont
/// ceux du serveur, pour que l'écran, le PDF et l'Excel disent le même nombre.
class OverviewHeadcount extends Equatable {
  final int total;
  final int addedToday;
  final int addedThisWeek;
  final int girls;
  final int boys;
  final int otherGender;
  final int girlsPercent;
  final int newStudents;
  final int formerStudents;
  final int newPercent;
  final int completeDossiers;
  final int incompleteDossiers;

  /// La complétude seule, désactivés compris (décision 5).
  final int completePercent;
  final int deactivated;

  const OverviewHeadcount({
    required this.total,
    required this.addedToday,
    required this.addedThisWeek,
    required this.girls,
    required this.boys,
    required this.otherGender,
    required this.girlsPercent,
    required this.newStudents,
    required this.formerStudents,
    required this.newPercent,
    required this.completeDossiers,
    required this.incompleteDossiers,
    required this.completePercent,
    required this.deactivated,
  });

  @override
  List<Object?> get props => [
    total,
    addedToday,
    addedThisWeek,
    girls,
    boys,
    otherGender,
    girlsPercent,
    newStudents,
    formerStudents,
    newPercent,
    completeDossiers,
    incompleteDossiers,
    completePercent,
    deactivated,
  ];
}

/// Un motif d'incomplétude et le nombre de dossiers à qui il manque. Les
/// motifs ne s'additionnent pas : un dossier peut en manquer plusieurs.
typedef MissingCount = ({DossierGap gap, int count});

/// « À traiter ». Les brouillons du poste n'y sont pas : ils se comptent sur
/// la tablette (décision 2), le serveur ne les connaît pas.
class ToProcess extends Equatable {
  /// Aucun tuteur avec un numéro complet (décision 3).
  final int withoutGuardian;
  final int incompleteDossiers;

  /// Toujours les quatre motifs, dans l'ordre du serveur.
  final List<MissingCount> missing;
  final int deactivated;

  /// `null` hors module de réinscription ou sans année précédente.
  final ReenrollmentDue? reenrollment;

  /// `null` si `arrearsAvailable` est faux.
  final ArrearsDue? arrears;

  const ToProcess({
    required this.withoutGuardian,
    required this.incompleteDossiers,
    required this.missing,
    required this.deactivated,
    this.reenrollment,
    this.arrears,
  });

  @override
  List<Object?> get props => [
    withoutGuardian,
    incompleteDossiers,
    missing,
    deactivated,
    reenrollment,
    arrears,
  ];
}

/// Les élèves de l'an dernier qui ne sont pas encore revenus.
class ReenrollmentDue extends Equatable {
  final String previousAcademicYearName;

  /// Avant l'échéance : en attente.
  final int pending;

  /// Après l'échéance : non réinscrits.
  final int notReenrolled;

  /// `yyyy-MM-dd`.
  final String? deadline;

  /// Échéance − aujourd'hui, en jours de Kinshasa ; négatif une fois passée.
  final int? daysToDeadline;
  final bool deadlinePassed;

  const ReenrollmentDue({
    required this.previousAcademicYearName,
    required this.pending,
    required this.notReenrolled,
    this.deadline,
    this.daysToDeadline,
    this.deadlinePassed = false,
  });

  @override
  List<Object?> get props => [
    previousAcademicYearName,
    pending,
    notReenrolled,
    deadline,
    daysToDeadline,
    deadlinePassed,
  ];
}

/// Les inscrits de l'année qui doivent encore sur l'an dernier (§6).
class ArrearsDue extends Equatable {
  final int students;

  /// Par devise présente, jamais additionnées entre elles.
  final MoneyBag totals;

  const ArrearsDue({required this.students, required this.totals});

  @override
  List<Object?> get props => [students, totals];
}
