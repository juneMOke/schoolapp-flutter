import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';

/// Où en est la saisie d'une classe (R5), jugé par le serveur.
enum ResultsFillState {
  ready('PRETE'),
  almost('PRESQUE'),
  late('EN_RETARD'),

  /// Hors compteurs : pas de barème, pas d'élève, étape pas commencée.
  noGrid('SANS_BAREME'),
  noStudent('SANS_ELEVE'),
  upcoming('A_VENIR'),

  /// Un état que cette version ne connaît pas : affiché neutre.
  unknown('');

  const ResultsFillState(this.wire);

  final String wire;

  static ResultsFillState fromWire(Object? value) {
    for (final state in values) {
      if (state != unknown && state.wire == value) return state;
    }
    return unknown;
  }

  /// Compte dans « 12 classes prêtes sur 18 ».
  bool get isCounted => this == ready || this == almost || this == late;
}

/// Les nombres d'une saisie : école, niveau ou classe.
class ResultsFillCounts extends Equatable {
  final int expected;
  final int filled;

  /// `null` : rien n'est attendu, l'écran montre « — ». 100 veut dire complet.
  final int? percent;
  final int missing;

  /// Les cours sans aucune note, et ceux à qui il en manque : jamais les mêmes.
  final int emptyCourses;
  final int partialCourses;

  /// Ceux à qui il manque au moins une note, les élèves sans aucune compris.
  final int incompleteStudents;

  const ResultsFillCounts({
    this.expected = 0,
    this.filled = 0,
    this.percent,
    this.missing = 0,
    this.emptyCourses = 0,
    this.partialCourses = 0,
    this.incompleteStudents = 0,
  });

  int get coursesToComplete => emptyCourses + partialCourses;

  @override
  List<Object?> get props => [
    expected,
    filled,
    percent,
    missing,
    emptyCourses,
    partialCourses,
    incompleteStudents,
  ];
}

/// Un cours à compléter dans une classe.
class ResultsMissingCourse extends Equatable {
  final String courseId;
  final String label;
  final int students;

  /// Aucune note.
  final bool empty;

  const ResultsMissingCourse({
    required this.courseId,
    required this.label,
    this.students = 0,
    this.empty = false,
  });

  @override
  List<Object?> get props => [courseId, label, students, empty];
}

/// La dernière relance d'une classe sur cette étape.
class ResultsReminderTrace extends Equatable {
  final DateTime? at;
  final int teachers;

  const ResultsReminderTrace({this.at, this.teachers = 0});

  @override
  List<Object?> get props => [at, teachers];
}

class ResultsClassFill extends Equatable {
  final String classroomId;
  final String name;
  final int students;
  final int courses;
  final ResultsFillState state;
  final ResultsFillCounts counts;

  /// Toute la liste, les cours vides d'abord ; l'écran en montre deux.
  final List<ResultsMissingCourse> missing;
  final ResultsReminderTrace? reminder;

  const ResultsClassFill({
    required this.classroomId,
    required this.name,
    this.students = 0,
    this.courses = 0,
    required this.state,
    this.counts = const ResultsFillCounts(),
    this.missing = const [],
    this.reminder,
  });

  @override
  List<Object?> get props => [
    classroomId,
    name,
    students,
    courses,
    state,
    counts,
    missing,
    reminder,
  ];
}

class ResultsLevelFill extends Equatable {
  final String levelId;
  final String label;
  final String? cycleId;
  final int classes;
  final int ready;
  final ResultsFillCounts counts;

  /// De la moins remplie à la plus remplie.
  final List<ResultsClassFill> lines;

  const ResultsLevelFill({
    required this.levelId,
    required this.label,
    this.cycleId,
    this.classes = 0,
    this.ready = 0,
    this.counts = const ResultsFillCounts(),
    this.lines = const [],
  });

  int countOf(ResultsFillState state) =>
      lines.where((c) => c.state == state).length;

  @override
  List<Object?> get props => [
    levelId,
    label,
    cycleId,
    classes,
    ready,
    counts,
    lines,
  ];
}

/// L'étape décrite : une période, ou l'examen d'un trimestre.
class ResultsFillStage extends Equatable {
  final String? cibleKey;
  final String? code;
  final String? label;
  final bool exam;

  const ResultsFillStage({
    this.cibleKey,
    this.code,
    this.label,
    this.exam = false,
  });

  @override
  List<Object?> get props => [cibleKey, code, label, exam];
}

/// `GET /tableau-de-bord/remplissage` : l'onglet « Remplissage des notes ».
class ResultsFilling extends Equatable {
  final ResultsFillStage stage;

  /// Plus aucune étape à saisir dans le périmètre.
  final bool allClosed;

  /// Faux tant que l'opérateur n'a pas approuvé le message : pas de bouton.
  final bool canRemind;
  final DateTime? situationAt;
  final ResultsFillCounts counts;
  final int classes;
  final int ready;
  final int almost;
  final int late;
  final List<ResultsLevelFill> levels;

  /// Posée quand la réponse vient de la copie de l'appareil (hors ligne).
  final DateTime? cachedAt;

  const ResultsFilling({
    this.stage = const ResultsFillStage(),
    this.allClosed = false,
    this.canRemind = false,
    this.situationAt,
    this.counts = const ResultsFillCounts(),
    this.classes = 0,
    this.ready = 0,
    this.almost = 0,
    this.late = 0,
    this.levels = const [],
    this.cachedAt,
  });

  ResultsFilling cached(DateTime at) => ResultsFilling(
    stage: stage,
    allClosed: allClosed,
    canRemind: canRemind,
    situationAt: situationAt,
    counts: counts,
    classes: classes,
    ready: ready,
    almost: almost,
    late: late,
    levels: levels,
    cachedAt: at,
  );

  /// Les classes à compléter : le badge de l'onglet (R4).
  int get toComplete => classes - ready;

  @override
  List<Object?> get props => [
    stage,
    allClosed,
    canRemind,
    situationAt,
    counts,
    classes,
    ready,
    almost,
    late,
    levels,
    cachedAt,
  ];
}

/// Un cours d'une classe, avec les élèves sans note.
class ResultsCourseFill extends Equatable {
  final String courseId;
  final String label;

  /// `null` : aucun enseignant, donc personne à relancer.
  final String? teacherId;
  final String? teacher;
  final int expected;
  final int filled;
  final bool empty;
  final List<ResultsStudent> studentsWithout;

  const ResultsCourseFill({
    required this.courseId,
    required this.label,
    this.teacherId,
    this.teacher,
    this.expected = 0,
    this.filled = 0,
    this.empty = false,
    this.studentsWithout = const [],
  });

  bool get isComplete => filled >= expected;

  @override
  List<Object?> get props => [
    courseId,
    label,
    teacherId,
    teacher,
    expected,
    filled,
    empty,
    studentsWithout,
  ];
}

class ResultsStudentFill extends Equatable {
  final ResultsStudent student;
  final List<String> courses;

  const ResultsStudentFill({required this.student, this.courses = const []});

  @override
  List<Object?> get props => [student, courses];
}

/// « Ce qui manque » (R8, R9) : une classe, par cours et par élève.
class ResultsClassFilling extends Equatable {
  final ResultsClassFill classe;
  final String level;
  final ResultsFillStage stage;
  final List<ResultsCourseFill> byCourse;
  final List<ResultsStudentFill> byStudent;

  const ResultsClassFilling({
    required this.classe,
    this.level = '',
    this.stage = const ResultsFillStage(),
    this.byCourse = const [],
    this.byStudent = const [],
  });

  @override
  List<Object?> get props => [classe, level, stage, byCourse, byStudent];
}

enum ResultsReminderStatus {
  /// Confiée à l'opérateur : pas « reçue ».
  sent('ENVOYEE'),
  alreadySent('DEJA_RELANCE'),
  noNumber('SANS_NUMERO'),
  unknown('');

  const ResultsReminderStatus(this.wire);

  final String wire;

  static ResultsReminderStatus fromWire(Object? value) {
    for (final status in values) {
      if (status != unknown && status.wire == value) return status;
    }
    return unknown;
  }
}

typedef ResultsReminded = ({
  String teacherId,
  String name,
  ResultsReminderStatus status,
});

/// Le résultat d'une relance, enseignant par enseignant.
class ResultsReminder extends Equatable {
  final DateTime? at;
  final List<ResultsReminded> results;

  const ResultsReminder({this.at, this.results = const []});

  int countOf(ResultsReminderStatus status) =>
      results.where((r) => r.status == status).length;

  @override
  List<Object?> get props => [at, results];
}
