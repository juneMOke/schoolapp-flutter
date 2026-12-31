import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';

enum EvaluationsStatus { loading, ready, failure }

/// Les trois listes de Mes évaluations.
enum EvaluationsList { courses, todo, coming }

/// Une évaluation et le cours qui la porte.
typedef CourseEvaluation = ({CourseTracking course, TrackedEvaluation eval});

const Object _keep = Object();

class EvaluationsState extends Equatable {
  final EvaluationsStatus status;
  final Failure? failure;

  /// Le jour de l'école.
  final DateTime today;
  final List<CourseTracking> courses;
  final EvaluationsList list;

  /// Le cours ouvert ; nul : la liste.
  final String? courseId;

  /// La période demandée dans ce cours ; nulle : celle en cours.
  final String? periodId;
  final bool periodIsExam;

  /// L'évaluation ouverte ; nulle : la liste ou le cours.
  final String? evaluationId;

  /// L'étape demandée ; nulle : celle que l'évaluation appelle.
  final EvaluationStep? step;

  const EvaluationsState({
    required this.today,
    this.status = EvaluationsStatus.loading,
    this.failure,
    this.courses = const [],
    this.list = EvaluationsList.courses,
    this.courseId,
    this.periodId,
    this.periodIsExam = false,
    this.evaluationId,
    this.step,
  });

  int get evaluationCount =>
      courses.fold(0, (sum, c) => sum + c.evaluations.length);

  /// À faire, de la plus ancienne à la plus récente.
  List<CourseEvaluation> get todo => _where((e) => e.isTodoOn(today));

  /// À venir, la plus proche en premier.
  List<CourseEvaluation> get coming => _where((e) => e.isComingOn(today));

  List<CourseEvaluation> _where(bool Function(TrackedEvaluation) keep) => [
    for (final course in courses)
      for (final eval in course.evaluations)
        if (keep(eval)) (course: course, eval: eval),
  ]..sort((a, b) => a.eval.date.compareTo(b.eval.date));

  CourseTracking? get course =>
      courses.where((c) => c.coursId == courseId).firstOrNull;

  /// L'évaluation ouverte et son cours ; `null` si elle a disparu.
  CourseEvaluation? get evaluation {
    for (final course in courses) {
      for (final eval in course.evaluations) {
        if (eval.id == evaluationId) return (course: course, eval: eval);
      }
    }
    return null;
  }

  /// La période affichée du cours ouvert.
  CoursePeriod? get period {
    final course = this.course;
    if (course == null) return null;
    return course.periods
            .where((p) => p.id == periodId && p.isExam == periodIsExam)
            .firstOrNull ??
        course.currentOn(today);
  }

  EvaluationsState copyWith({
    EvaluationsStatus? status,
    Object? failure = _keep,
    DateTime? today,
    List<CourseTracking>? courses,
    EvaluationsList? list,
    Object? courseId = _keep,
    Object? periodId = _keep,
    bool? periodIsExam,
    Object? evaluationId = _keep,
    Object? step = _keep,
  }) => EvaluationsState(
    status: status ?? this.status,
    failure: failure == _keep ? this.failure : failure as Failure?,
    today: today ?? this.today,
    courses: courses ?? this.courses,
    list: list ?? this.list,
    courseId: courseId == _keep ? this.courseId : courseId as String?,
    periodId: periodId == _keep ? this.periodId : periodId as String?,
    periodIsExam: periodIsExam ?? this.periodIsExam,
    evaluationId: evaluationId == _keep
        ? this.evaluationId
        : evaluationId as String?,
    step: step == _keep ? this.step : step as EvaluationStep?,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    today,
    courses,
    list,
    courseId,
    periodId,
    periodIsExam,
    evaluationId,
    step,
  ];
}
