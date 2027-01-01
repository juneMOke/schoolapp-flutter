import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/course_programme/domain/entities/ressource_draft.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';

/// Un cours de l'enseignant dans une classe : une branche, une classe.
typedef ClassCourse = ({String coursId, String classroomId, String branchId});

/// Où en est l'envoi d'un chapitre écrit sur la tablette.
typedef ChapterSync = ({RecordSyncState state, String? code});

/// La prochaine séance d'une classe, à l'heure de l'école ; [ongoing] : elle
/// a commencé.
typedef NextSession = ({DateTime start, bool ongoing});

/// « Mathématiques, 7e CTEB » : un seul cours pour toutes les classes d'un
/// même niveau. Le programme a la forme de celui de la direction, avancement
/// compris, mais tout est lu et calculé sur la tablette.
class TeacherCourse extends Equatable {
  final ProgrammeDetail programme;
  final String yearId;
  final List<ClassCourse> courses;

  /// Chapitre commun → cours → le chapitre de classe que citent le journal et
  /// les évaluations.
  final Map<String, Map<String, String>> classChapters;

  /// Les leçons dont l'enseignant a rédigé le contenu.
  final Set<String> readyLessons;

  /// Les chapitres que l'enseignant a ajoutés.
  final Set<String> mine;

  /// Seulement les chapitres qui ne sont pas encore au serveur.
  final Map<String, ChapterSync> unsent;

  /// Le rang de chaque classe parmi toutes celles de l'enseignant : sa
  /// couleur.
  final Map<String, int> tones;
  final Map<String, NextSession> next;

  const TeacherCourse({
    required this.programme,
    this.yearId = '',
    this.courses = const [],
    this.classChapters = const {},
    this.readyLessons = const {},
    this.mine = const {},
    this.unsent = const {},
    this.tones = const {},
    this.next = const {},
  });

  String get id => programme.id;

  bool get late => programme.summary.late;

  int toneOf(ProgrammeClass c) => tones[c.id] ?? 0;

  /// Les leçons du cours déjà rédigées.
  int get readyCount => programme.chapters.fold(
    0,
    (n, c) => n + c.lessons.where((l) => readyLessons.contains(l.id)).length,
  );

  /// Le chapitre de [classroomId] pour ce chapitre commun, et son cours.
  ({String coursId, String chapitreId})? classChapter(
    String chapterId,
    String classroomId,
  ) {
    final ids = classChapters[chapterId] ?? const {};
    for (final c in courses) {
      if (c.classroomId != classroomId) continue;
      if (ids[c.coursId] case final id?) {
        return (coursId: c.coursId, chapitreId: id);
      }
    }
    return null;
  }

  TeacherCourse withNext(Map<String, NextSession> next) => TeacherCourse(
    programme: programme,
    yearId: yearId,
    courses: courses,
    classChapters: classChapters,
    readyLessons: readyLessons,
    mine: mine,
    unsent: unsent,
    tones: tones,
    next: next,
  );

  @override
  List<Object?> get props => [
    programme,
    yearId,
    courses,
    classChapters,
    readyLessons,
    mine,
    unsent,
    tones,
    next,
  ];
}

/// Ce que la tablette sait des cours de l'enseignant.
class TeacherCourses extends Equatable {
  final List<TeacherCourse> courses;

  /// Il a des cours, mais leurs programmes ne sont jamais descendus : la
  /// liste vide ne dit rien.
  final bool awaitingFirstPull;

  const TeacherCourses({
    this.courses = const [],
    this.awaitingFirstPull = false,
  });

  List<TeacherCourse> get lateOnes => [
    for (final c in courses)
      if (c.late) c,
  ];

  @override
  List<Object?> get props => [courses, awaitingFirstPull];
}

/// Un chapitre enregistré ; [resourcesKept] : ses ressources l'ont été aussi.
typedef SavedChapter = ({String id, bool resourcesKept});

/// Un chapitre à ajouter, ou refusé et à corriger ([id] non nul).
class TeacherChapterDraft extends Equatable {
  final String? id;
  final String branchId;
  final String title;
  final String? periodId;
  final List<String> lessons;
  final List<String> goals;
  final List<String> strategies;

  /// Les ressources à joindre ; celles déjà jointes n'y reviennent pas.
  final List<RessourceDraft> resources;

  /// Des ressources déjà jointes, à retirer.
  final List<String> removedResources;

  const TeacherChapterDraft({
    this.id,
    required this.branchId,
    required this.title,
    this.periodId,
    this.lessons = const [],
    this.goals = const [],
    this.strategies = const [],
    this.resources = const [],
    this.removedResources = const [],
  });

  @override
  List<Object?> get props => [
    id,
    branchId,
    title,
    periodId,
    lessons,
    goals,
    strategies,
    resources,
    removedResources,
  ];
}
