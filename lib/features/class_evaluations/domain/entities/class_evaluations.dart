import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';

/// Pourquoi un élève est signalé dans un cours ; le serveur en décide.
enum AlertReason { below50, drop, absences }

typedef EvaluationTeacher = ({String id, String name, String? sex});

/// Une évaluation dans une liste : ses dates, son barème, où en est sa saisie.
class EvaluationLine extends Equatable {
  final String id;
  final TypeEvaluation type;
  final String? title;
  final DateTime date;
  final double? maxPoints;
  final int weight;

  /// Les notes saisies.
  final int marks;

  /// En pourcentage ; nulle tant que rien n'est noté.
  final double? average;
  final bool draft;
  final bool marksPublished;

  const EvaluationLine({
    required this.id,
    required this.type,
    required this.date,
    this.title,
    this.maxPoints,
    this.weight = 1,
    this.marks = 0,
    this.average,
    this.draft = false,
    this.marksPublished = false,
  });

  @override
  List<Object?> get props => [
    id,
    type,
    title,
    date,
    maxPoints,
    weight,
    marks,
    average,
    draft,
    marksPublished,
  ];
}

/// Un cours de la classe, résumé.
class CourseFollowUp extends Equatable {
  final String id;
  final String branch;
  final EvaluationTeacher? teacher;
  final int graded;
  final int total;
  final double? average;

  /// Contre la période précédente, en points.
  final double? delta;
  final int above50;
  final int gradedStudents;
  final int flagged;
  final bool stopped;
  final List<EvaluationLine> latest;

  const CourseFollowUp({
    required this.id,
    required this.branch,
    this.teacher,
    this.graded = 0,
    this.total = 0,
    this.average,
    this.delta,
    this.above50 = 0,
    this.gradedStudents = 0,
    this.flagged = 0,
    this.stopped = false,
    this.latest = const [],
  });

  @override
  List<Object?> get props => [
    id,
    branch,
    teacher,
    graded,
    total,
    average,
    delta,
    above50,
    gradedStudents,
    flagged,
    stopped,
    latest,
  ];
}

/// Un cours où l'élève est signalé, et pourquoi.
typedef StudentAlert = ({
  String courseId,
  String branch,
  double? percent,
  Set<AlertReason> reasons,
  double? drop,
  int absences,
});

class StudentInDifficulty extends Equatable {
  /// À partir de ce nombre de cours, l'élève passe en tête de liste.
  static const manyCourses = 3;

  final String id;
  final String name;
  final String? sex;
  final int gradedCourses;
  final List<StudentAlert> alerts;

  const StudentInDifficulty({
    required this.id,
    required this.name,
    this.sex,
    this.gradedCourses = 0,
    this.alerts = const [],
  });

  bool get inManyCourses => alerts.length >= manyCourses;

  @override
  List<Object?> get props => [
    id,
    name,
    sex,
    gradedCourses,
    for (final a in alerts) ...[
      a.courseId,
      a.branch,
      a.percent,
      a.reasons,
      a.drop,
      a.absences,
    ],
  ];
}

typedef UpcomingEvaluation = ({
  String courseId,
  String branch,
  EvaluationLine evaluation,
});

/// Les évaluations d'une classe.
class ClassEvaluations extends Equatable {
  final String classroomId;
  final String name;
  final int students;
  final double? average;
  final int graded;
  final int total;
  final String? periodLabel;
  final List<CourseFollowUp> courses;
  final List<StudentInDifficulty> inDifficulty;
  final List<UpcomingEvaluation> upcoming;

  const ClassEvaluations({
    required this.classroomId,
    required this.name,
    this.students = 0,
    this.average,
    this.graded = 0,
    this.total = 0,
    this.periodLabel,
    this.courses = const [],
    this.inDifficulty = const [],
    this.upcoming = const [],
  });

  CourseFollowUp? course(String? id) =>
      courses.where((c) => c.id == id).firstOrNull;

  List<UpcomingEvaluation> upcomingOf(String courseId) => [
    for (final u in upcoming)
      if (u.courseId == courseId) u,
  ];

  @override
  List<Object?> get props => [
    classroomId,
    name,
    students,
    average,
    graded,
    total,
    periodLabel,
    courses,
    inDifficulty,
    upcoming,
  ];
}
