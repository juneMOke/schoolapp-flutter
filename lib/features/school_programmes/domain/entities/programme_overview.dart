import 'package:equatable/equatable.dart';

/// Un niveau de l'école qui a au moins une classe cette année.
class ProgrammeLevel extends Equatable {
  final String id;
  final String name;

  const ProgrammeLevel({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class ProgrammeClass extends Equatable {
  final String id;
  final String name;
  final int students;

  const ProgrammeClass({
    required this.id,
    required this.name,
    this.students = 0,
  });

  @override
  List<Object?> get props => [id, name, students];
}

class ProgrammeTeacher extends Equatable {
  final String id;
  final String name;

  const ProgrammeTeacher({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

/// Où en est une classe dans un programme. Tout est calculé par le serveur.
class ClassProgress extends Equatable {
  final String classroomId;

  /// La part vue ; nulle sans leçon à compter.
  final int? seen;

  /// Où elle devrait en être ; nul sans calendrier publié.
  final int? expected;
  final bool late;
  final bool started;
  final int lessonsDone;
  final int lessonsCounted;

  /// La leçon où elle en est ; nulles, programme terminé ou vide.
  final String? currentChapterId;
  final String? currentLessonId;
  final List<ProgrammeTeacher> teachers;

  const ClassProgress({
    required this.classroomId,
    this.seen,
    this.expected,
    this.late = false,
    this.started = false,
    this.lessonsDone = 0,
    this.lessonsCounted = 0,
    this.currentChapterId,
    this.currentLessonId,
    this.teachers = const [],
  });

  /// Rien de vu, et rien à lui reprocher : ni pourcentage ni jauge.
  bool get idle => !started && !late;

  @override
  List<Object?> get props => [
    classroomId,
    seen,
    expected,
    late,
    started,
    lessonsDone,
    lessonsCounted,
    currentChapterId,
    currentLessonId,
    teachers,
  ];
}

/// Le programme d'une matière à un niveau, commun à toutes ses classes.
class ProgrammeSummary extends Equatable {
  final String id;
  final String subject;
  final String? domain;
  final int chapters;
  final int lessons;

  /// Leçons laissées de côté qui attendent une réponse.
  final int untreated;
  final List<ClassProgress> classes;

  const ProgrammeSummary({
    required this.id,
    required this.subject,
    this.domain,
    this.chapters = 0,
    this.lessons = 0,
    this.untreated = 0,
    this.classes = const [],
  });

  bool get late => classes.any((c) => c.late);

  ClassProgress? of(String classroomId) =>
      classes.where((c) => c.classroomId == classroomId).firstOrNull;

  @override
  List<Object?> get props => [
    id,
    subject,
    domain,
    chapters,
    lessons,
    untreated,
    classes,
  ];
}

/// Les programmes d'un niveau, et les niveaux qu'on peut choisir.
class ProgrammesOverview extends Equatable {
  final String? levelId;
  final List<ProgrammeLevel> levels;
  final List<ProgrammeClass> classes;
  final List<ProgrammeSummary> programmes;

  const ProgrammesOverview({
    this.levelId,
    this.levels = const [],
    this.classes = const [],
    this.programmes = const [],
  });

  ProgrammeLevel? get level =>
      levels.where((l) => l.id == levelId).firstOrNull ?? levels.firstOrNull;

  List<ProgrammeSummary> get lateOnes => [
    for (final p in programmes)
      if (p.late) p,
  ];

  int get untreated => programmes.fold(0, (sum, p) => sum + p.untreated);

  /// Les domaines dans l'ordre de la grille : leur rang donne la couleur.
  int domainIndex(ProgrammeSummary programme) {
    final domains = <String?>[];
    for (final p in programmes) {
      if (!domains.contains(p.domain)) domains.add(p.domain);
    }
    final index = domains.indexOf(programme.domain);
    return index < 0 ? 0 : index;
  }

  @override
  List<Object?> get props => [levelId, levels, classes, programmes];
}
