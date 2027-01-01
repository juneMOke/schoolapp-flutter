part of 'class_evaluations_cubit.dart';

enum LevelLoad { loading, ready, failure }

/// Les tuiles de la classe.
enum ClassView { courses, students, upcoming }

/// Les onglets d'un cours ; [evaluations] est celui de l'adresse nue.
enum CourseTab { evaluations, trend, students }

/// Les onglets d'une évaluation.
enum SheetTab { subject, results, marks }

/// Ce qu'un des trois niveaux montre.
class Level<T> extends Equatable {
  final LevelLoad load;
  final T? data;
  final Failure? failure;

  const Level({this.load = LevelLoad.loading, this.data, this.failure});

  const Level.ready(T this.data) : load = LevelLoad.ready, failure = null;

  const Level.failed(Failure this.failure)
    : load = LevelLoad.failure,
      data = null;

  @override
  List<Object?> get props => [load, data, failure];
}

class ClassEvaluationsState extends Equatable {
  /// Les classes de l'année, dans l'ordre des niveaux ; nulles : pas lues.
  final List<TimetableClassOption>? classes;
  final String? classroomId;
  final ClassView view;

  /// Le cours ouvert, et l'évaluation ouverte dans ce cours.
  final String? courseId;
  final CourseTab courseTab;

  /// L'élève dont la courbe s'ajoute à celle de la classe.
  final String? followedId;
  final String? evaluationId;

  /// Nul : l'onglet qui convient à l'évaluation.
  final SheetTab? sheetTab;

  final Level<ClassEvaluations> classroomLevel;
  final Level<CourseEvaluations> courseLevel;
  final Level<EvaluationSheet> sheetLevel;

  const ClassEvaluationsState({
    this.classes,
    this.classroomId,
    this.view = ClassView.courses,
    this.courseId,
    this.courseTab = CourseTab.evaluations,
    this.followedId,
    this.evaluationId,
    this.sheetTab,
    this.classroomLevel = const Level(),
    this.courseLevel = const Level(),
    this.sheetLevel = const Level(),
  });

  TimetableClassOption? get classroom =>
      classes?.where((c) => c.classroomId == classroomId).firstOrNull;

  /// Les résultats d'une évaluation notée, le sujet des autres.
  SheetTab get shownSheetTab =>
      sheetTab ??
      (sheetLevel.data?.results == null ? SheetTab.subject : SheetTab.results);

  /// Le cours de cette évaluation, s'il est lu.
  CourseEvaluations? courseOf(EvaluationSheet sheet) =>
      courseLevel.data?.courseId == sheet.courseId ? courseLevel.data : null;

  ClassEvaluationsState copyWith({
    List<TimetableClassOption>? classes,
    String? Function()? classroomId,
    ClassView? view,
    String? Function()? courseId,
    CourseTab? courseTab,
    String? Function()? followedId,
    String? Function()? evaluationId,
    SheetTab? Function()? sheetTab,
    Level<ClassEvaluations>? classroomLevel,
    Level<CourseEvaluations>? courseLevel,
    Level<EvaluationSheet>? sheetLevel,
  }) => ClassEvaluationsState(
    classes: classes ?? this.classes,
    classroomId: classroomId == null ? this.classroomId : classroomId(),
    view: view ?? this.view,
    courseId: courseId == null ? this.courseId : courseId(),
    courseTab: courseTab ?? this.courseTab,
    followedId: followedId == null ? this.followedId : followedId(),
    evaluationId: evaluationId == null ? this.evaluationId : evaluationId(),
    sheetTab: sheetTab == null ? this.sheetTab : sheetTab(),
    classroomLevel: classroomLevel ?? this.classroomLevel,
    courseLevel: courseLevel ?? this.courseLevel,
    sheetLevel: sheetLevel ?? this.sheetLevel,
  );

  @override
  List<Object?> get props => [
    classes,
    classroomId,
    view,
    courseId,
    courseTab,
    followedId,
    evaluationId,
    sheetTab,
    classroomLevel,
    courseLevel,
    sheetLevel,
  ];
}
