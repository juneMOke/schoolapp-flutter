import 'package:equatable/equatable.dart';

/// Une séance placée dans l'emploi du temps publié ; [weekday] : 1, lundi.
typedef CourseSession = ({int weekday, String start});

/// Le titulaire d'un cours et ses heures dans toute l'école.
class CourseTeacher extends Equatable {
  final String id;
  final String name;

  /// `M`, `F`, ou nul.
  final String? sex;
  final int load;

  const CourseTeacher({
    required this.id,
    required this.name,
    this.sex,
    this.load = 0,
  });

  @override
  List<Object?> get props => [id, name, sex, load];
}

class ClassCourse extends Equatable {
  final String id;
  final int version;
  final String branch;

  /// Nulle : la branche est seule dans sa matière.
  final String? subject;
  final CourseTeacher? teacher;

  /// Par semaine ; nul : pas encore fixées.
  final int? hours;
  final List<CourseSession> sessions;

  /// Les maximums de la grille ; 0 : pas d'examen.
  final int periodMax;
  final int examMax;
  final int chapters;

  /// La part du programme vue, en % ; nulle : pas commencé.
  final int? progress;
  final int evaluations;
  final DateTime? stoppedAt;

  const ClassCourse({
    required this.id,
    required this.version,
    required this.branch,
    this.subject,
    this.teacher,
    this.hours,
    this.sessions = const [],
    this.periodMax = 0,
    this.examMax = 0,
    this.chapters = 0,
    this.progress,
    this.evaluations = 0,
    this.stoppedAt,
  });

  int get placed => sessions.length;

  bool get stopped => stoppedAt != null;

  /// Des heures manquent à l'emploi du temps, ou ne sont pas encore fixées.
  bool get toPlace => !stopped && (hours == null || placed < hours!);

  bool get toAssign => !stopped && teacher == null;

  @override
  List<Object?> get props => [
    id,
    version,
    branch,
    subject,
    teacher,
    hours,
    sessions,
    periodMax,
    examMax,
    chapters,
    progress,
    evaluations,
    stoppedAt,
  ];
}

/// Un domaine du bulletin et ses cours, dans l'ordre du bulletin.
class CourseDomain extends Equatable {
  final String? id;

  /// Nul : les cours sans domaine.
  final String? label;
  final List<ClassCourse> courses;

  const CourseDomain({this.id, this.label, required this.courses});

  int get hours => courses.fold(0, (sum, c) => sum + (c.hours ?? 0));

  CourseDomain withCourses(List<ClassCourse> courses) =>
      CourseDomain(id: id, label: label, courses: courses);

  @override
  List<Object?> get props => [id, label, courses];
}

class ClassCourses extends Equatable {
  final String classroomId;
  final String name;
  final int students;
  final String? room;

  /// La classe ne suit encore aucune grille : elle n'a pas de cours.
  final bool withoutGrid;
  final bool timetablePublished;
  final List<CourseDomain> domains;

  const ClassCourses({
    required this.classroomId,
    required this.name,
    this.students = 0,
    this.room,
    this.withoutGrid = false,
    this.timetablePublished = false,
    this.domains = const [],
  });

  Iterable<ClassCourse> get all => domains.expand((d) => d.courses);

  Iterable<ClassCourse> get active => all.where((c) => !c.stopped);

  int get hours => active.fold(0, (sum, c) => sum + (c.hours ?? 0));

  ClassCourse? course(String? id) => all.where((c) => c.id == id).firstOrNull;

  /// Les domaines qui gardent au moins un cours.
  List<CourseDomain> where(bool Function(ClassCourse course) test) => [
    for (final d in domains)
      if (d.courses.where(test).toList() case final kept when kept.isNotEmpty)
        d.withCourses(kept),
  ];

  ClassCourses replacing(ClassCourse course) => ClassCourses(
    classroomId: classroomId,
    name: name,
    students: students,
    room: room,
    withoutGrid: withoutGrid,
    timetablePublished: timetablePublished,
    domains: [
      for (final d in domains)
        d.withCourses([
          for (final c in d.courses) c.id == course.id ? course : c,
        ]),
    ],
  );

  @override
  List<Object?> get props => [
    classroomId,
    name,
    students,
    room,
    withoutGrid,
    timetablePublished,
    domains,
  ];
}

/// Un enseignant proposé pour un cours, dans l'ordre du serveur.
class TeacherChoice extends Equatable {
  final CourseTeacher teacher;
  final List<String> subjects;
  final bool sameBranch;

  /// Les séances de ce cours où il a déjà classe ailleurs.
  final List<CourseSession> conflicts;

  const TeacherChoice({
    required this.teacher,
    this.subjects = const [],
    this.sameBranch = false,
    this.conflicts = const [],
  });

  @override
  List<Object?> get props => [teacher, subjects, sameBranch, conflicts];
}
