part of 'class_courses_cubit.dart';

enum CoursesLoad { loading, ready, failure }

/// Les tuiles du bandeau.
enum CoursesView { all, toPlace, toAssign }

class ClassCoursesState extends Equatable {
  /// Les classes de l'année, dans l'ordre des niveaux ; nulles : pas lues.
  final List<TimetableClassOption>? classes;
  final String? classroomId;
  final CoursesLoad load;
  final ClassCourses? data;
  final Failure? failure;
  final CoursesView view;

  /// Le cours ouvert dans sa fenêtre.
  final String? courseId;

  /// Le cours qui vient d'être enregistré : sa ligne s'allume.
  final String? savedId;

  const ClassCoursesState({
    this.classes,
    this.classroomId,
    this.load = CoursesLoad.loading,
    this.data,
    this.failure,
    this.view = CoursesView.all,
    this.courseId,
    this.savedId,
  });

  TimetableClassOption? get classroom =>
      classes?.where((c) => c.classroomId == classroomId).firstOrNull;

  /// Les classes du même niveau.
  List<TimetableClassOption> get siblings => [
    for (final c in classes ?? const <TimetableClassOption>[])
      if (levelKey(c) == levelKey(classroom)) c,
  ];

  /// Un même code de niveau peut servir dans deux cycles.
  static String? levelKey(TimetableClassOption? c) =>
      c == null ? null : '${c.cycleCode}|${c.levelCode}';

  /// Les domaines que montre la tuile choisie, cours arrêtés exclus.
  List<CourseDomain> get shown =>
      data?.where(
        (c) => switch (view) {
          CoursesView.all => !c.stopped,
          CoursesView.toPlace => c.toPlace,
          CoursesView.toAssign => c.toAssign,
        },
      ) ??
      const [];

  /// Les cours arrêtés, sous la liste complète.
  List<ClassCourse> get stopped => [
    if (view == CoursesView.all)
      for (final c in data?.all ?? const <ClassCourse>[])
        if (c.stopped) c,
  ];

  ClassCoursesState copyWith({
    List<TimetableClassOption>? classes,
    String? Function()? classroomId,
    CoursesLoad? load,
    ClassCourses? Function()? data,
    Failure? Function()? failure,
    CoursesView? view,
    String? Function()? courseId,
    String? Function()? savedId,
  }) => ClassCoursesState(
    classes: classes ?? this.classes,
    classroomId: classroomId == null ? this.classroomId : classroomId(),
    load: load ?? this.load,
    data: data == null ? this.data : data(),
    failure: failure == null ? this.failure : failure(),
    view: view ?? this.view,
    courseId: courseId == null ? this.courseId : courseId(),
    savedId: savedId == null ? this.savedId : savedId(),
  );

  @override
  List<Object?> get props => [
    classes,
    classroomId,
    load,
    data,
    failure,
    view,
    courseId,
    savedId,
  ];
}
