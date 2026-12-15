import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Où en est le retour des élèves de l'an dernier (§5).
///
/// On a toujours `reenrolled + pending + notReenrolled + adjourned =
/// expected` (A8) ; [ReenrollmentCounts.isBalanced] le vérifie.
class ReenrollmentCounts extends Equatable {
  final int expected;
  final int reenrolled;
  final int pending;
  final int notReenrolled;
  final int adjourned;

  const ReenrollmentCounts({
    required this.expected,
    required this.reenrolled,
    required this.pending,
    required this.notReenrolled,
    required this.adjourned,
  });

  bool get isBalanced =>
      reenrolled + pending + notReenrolled + adjourned == expected;

  /// À relancer : en attente avant l'échéance, non réinscrits après. Les
  /// ajournés n'y sont jamais.
  int toChase({required bool deadlinePassed}) =>
      deadlinePassed ? notReenrolled : pending;

  @override
  List<Object?> get props => [
    expected,
    reenrolled,
    pending,
    notReenrolled,
    adjourned,
  ];
}

/// Une classe de l'an dernier ; [previousClassroomId] `null` pour les élèves
/// qui n'avaient pas de classe.
class ReenrollmentClassRow extends Equatable {
  final String? previousClassroomId;
  final String? previousClassroomName;
  final String? previousLevelLabel;

  /// Le niveau suivant ; `null` s'il n'y en a pas.
  final String? targetLevelLabel;
  final ReenrollmentCounts counts;
  final int ratePercent;

  const ReenrollmentClassRow({
    this.previousClassroomId,
    this.previousClassroomName,
    this.previousLevelLabel,
    this.targetLevelLabel,
    required this.counts,
    required this.ratePercent,
  });

  @override
  List<Object?> get props => [
    previousClassroomId,
    previousClassroomName,
    targetLevelLabel,
    counts,
    ratePercent,
  ];
}

class ReenrollmentOverview extends Equatable {
  final DateTime situationAt;
  final String previousAcademicYearId;
  final String previousAcademicYearName;

  /// `yyyy-MM-dd`.
  final String? deadline;
  final int? daysToDeadline;
  final bool deadlinePassed;
  final ReenrollmentCounts counts;
  final int ratePercent;
  final List<ReenrollmentClassRow> classes;
  final ReenrollmentClassRow? unassigned;

  const ReenrollmentOverview({
    required this.situationAt,
    required this.previousAcademicYearId,
    required this.previousAcademicYearName,
    this.deadline,
    this.daysToDeadline,
    this.deadlinePassed = false,
    required this.counts,
    required this.ratePercent,
    required this.classes,
    this.unassigned,
  });

  @override
  List<Object?> get props => [
    situationAt,
    previousAcademicYearId,
    deadline,
    daysToDeadline,
    deadlinePassed,
    counts,
    ratePercent,
    classes,
    unassigned,
  ];
}

/// La demande de la liste « À relancer » (`/reenrollment/pending`).
class PendingReenrollmentQuery extends Equatable {
  final bool deadlinePassed;
  final String? previousClassroomId;
  final int page;
  final int size;

  const PendingReenrollmentQuery({
    required this.deadlinePassed,
    this.previousClassroomId,
    this.page = 0,
    this.size = 10,
  });

  Map<String, dynamic> toQuery() => {
    'status': deadlinePassed ? 'NOT_REENROLLED' : 'PENDING',
    'previousClassroomId': ?previousClassroomId,
    'page': page,
    'size': size,
  };

  @override
  List<Object?> get props => [deadlinePassed, previousClassroomId, page, size];
}

/// Un élève de l'an dernier pas encore revenu.
class PendingReenrollmentRow extends Equatable {
  final String studentId;
  final String? matriculationNumber;
  final String lastName;
  final String? surname;
  final String? firstName;
  final String? gender;
  final String? previousClassroomName;
  final String? previousLevelLabel;
  final String? targetLevelLabel;
  final String? guardianName;
  final String? guardianPhone;

  /// Reste dû sur l'an dernier ; `null` = colonne non servie.
  final MoneyBag? arrears;

  const PendingReenrollmentRow({
    required this.studentId,
    this.matriculationNumber,
    required this.lastName,
    this.surname,
    this.firstName,
    this.gender,
    this.previousClassroomName,
    this.previousLevelLabel,
    this.targetLevelLabel,
    this.guardianName,
    this.guardianPhone,
    this.arrears,
  });

  @override
  List<Object?> get props => [studentId, targetLevelLabel, arrears];
}

class PendingReenrollmentPage extends Equatable {
  final List<PendingReenrollmentRow> rows;
  final int page;
  final int totalPages;
  final int totalElements;

  const PendingReenrollmentPage({
    required this.rows,
    required this.page,
    required this.totalPages,
    required this.totalElements,
  });

  @override
  List<Object?> get props => [rows, page, totalPages, totalElements];
}
