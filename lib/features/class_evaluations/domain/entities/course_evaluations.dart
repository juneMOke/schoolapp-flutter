import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_note.dart';
import 'package:school_app_flutter/features/class_evaluations/domain/entities/class_evaluations.dart';

typedef ClassroomRef = ({String id, String name, int students});

/// Une colonne de l'année : une période, ou l'examen d'un semestre.
class EvaluationPeriod extends Equatable {
  final String id;
  final String label;
  final bool closed;
  final bool exam;
  final bool current;
  final List<EvaluationLine> evaluations;

  const EvaluationPeriod({
    required this.id,
    required this.label,
    this.closed = false,
    this.exam = false,
    this.current = false,
    this.evaluations = const [],
  });

  @override
  List<Object?> get props => [id, label, closed, exam, current, evaluations];
}

typedef StudentMark = ({double? percent, StatutNote? status});

/// Un élève de la classe dans ce cours, sur la période en cours.
class CourseStudent extends Equatable {
  final String id;
  final String name;
  final String? sex;
  final int? rank;
  final double? percent;
  final Set<AlertReason> reasons;
  final double? drop;
  final int absences;

  /// Par évaluation de l'année.
  final Map<String, StudentMark> marks;

  const CourseStudent({
    required this.id,
    required this.name,
    this.sex,
    this.rank,
    this.percent,
    this.reasons = const {},
    this.drop,
    this.absences = 0,
    this.marks = const {},
  });

  bool get flagged => reasons.isNotEmpty;

  @override
  List<Object?> get props => [
    id,
    name,
    sex,
    rank,
    percent,
    reasons,
    drop,
    absences,
    marks,
  ];
}

class CourseEvaluations extends Equatable {
  final String courseId;
  final String branch;
  final ClassroomRef classroom;
  final EvaluationTeacher? teacher;
  final double? average;
  final int graded;
  final int total;
  final int flagged;
  final bool stopped;
  final List<EvaluationPeriod> periods;

  /// Toute la classe, par nom.
  final List<CourseStudent> students;

  const CourseEvaluations({
    required this.courseId,
    required this.branch,
    required this.classroom,
    this.teacher,
    this.average,
    this.graded = 0,
    this.total = 0,
    this.flagged = 0,
    this.stopped = false,
    this.periods = const [],
    this.students = const [],
  });

  /// Les points de la courbe, dans l'ordre du temps.
  List<EvaluationLine> get curve => [
    for (final p in periods)
      for (final e in p.evaluations)
        if (e.average != null) e,
  ]..sort((a, b) => a.date.compareTo(b.date));

  /// Du premier au dernier ; sans rang à la fin.
  List<CourseStudent> get ranking => [...students]
    ..sort((a, b) {
      final ra = a.rank, rb = b.rank;
      if (ra == null || rb == null) {
        return ra == rb ? a.name.compareTo(b.name) : (ra == null ? 1 : -1);
      }
      return ra == rb ? a.name.compareTo(b.name) : ra.compareTo(rb);
    });

  @override
  List<Object?> get props => [
    courseId,
    branch,
    classroom,
    teacher,
    average,
    graded,
    total,
    flagged,
    stopped,
    periods,
    students,
  ];
}
