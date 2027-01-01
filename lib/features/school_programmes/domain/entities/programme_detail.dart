import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';

/// Où en est une leçon dans une classe.
enum LessonProgress { done, untreated, ongoing, coming }

/// Où en est un chapitre dans une classe.
enum ChapterProgress { done, ongoing, coming }

class ProgrammePeriod extends Equatable {
  final String id;

  /// Son rang dans l'année, de 1 à n.
  final int rank;

  /// Le nom donné par la grille ; nul, « 2ème période ».
  final String? name;
  final DateTime? start;
  final DateTime? end;
  final bool closed;

  const ProgrammePeriod({
    required this.id,
    required this.rank,
    this.name,
    this.start,
    this.end,
    this.closed = false,
  });

  bool isCurrentOn(DateTime day) {
    final (from, to) = (start, end);
    return !closed &&
        from != null &&
        to != null &&
        !day.isBefore(from) &&
        !day.isAfter(to);
  }

  bool isComingOn(DateTime day) => !closed && (start?.isAfter(day) ?? false);

  @override
  List<Object?> get props => [id, rank, name, start, end, closed];
}

/// Une branche de la grille : « Algèbre » dans « Mathématiques ».
class ProgrammeBranch extends Equatable {
  final String id;
  final String name;

  const ProgrammeBranch({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class LessonState extends Equatable {
  final LessonProgress progress;

  /// Pourquoi l'enseignant l'a laissée de côté.
  final String? reason;

  /// Le jour de la séance qui l'a terminée ; nul si on ne le connaît pas.
  final DateTime? doneOn;

  const LessonState(this.progress, {this.reason, this.doneOn});

  @override
  List<Object?> get props => [progress, reason, doneOn];
}

class ProgrammeLesson extends Equatable {
  final String id;
  final String title;
  final String? goal;
  final String? code;

  /// Par classe ; absente, à venir.
  final Map<String, LessonState> states;

  const ProgrammeLesson({
    required this.id,
    required this.title,
    this.goal,
    this.code,
    this.states = const {},
  });

  LessonState of(String classroomId) =>
      states[classroomId] ?? const LessonState(LessonProgress.coming);

  /// Une classe l'a vue, la voit ou l'a laissée de côté : on ne la retire plus.
  bool get used =>
      states.values.any((s) => s.progress != LessonProgress.coming);

  @override
  List<Object?> get props => [id, title, goal, code, states];
}

class ProgrammeChapter extends Equatable {
  final String id;
  final String branchId;
  final String title;

  /// Nulle : le chapitre n'est rangé dans aucune période.
  final String? periodId;

  /// L'enseignant qui l'a ajouté pour ses classes ; nul, un chapitre de
  /// l'école.
  final ProgrammeTeacher? author;
  final bool ofSchool;
  final List<ProgrammeLesson> lessons;

  /// Les classes qui l'ont commencé : il garde sa place et sa période.
  final List<String> startedIn;
  final Map<String, ChapterProgress> states;

  const ProgrammeChapter({
    required this.id,
    required this.branchId,
    required this.title,
    this.periodId,
    this.author,
    this.ofSchool = true,
    this.lessons = const [],
    this.startedIn = const [],
    this.states = const {},
  });

  bool get started => startedIn.isNotEmpty;

  /// Commencé dans une période : il la garde. Un chapitre de la v1 commencé
  /// sans période peut encore en recevoir une.
  bool get settled => started && periodId != null;

  /// Nul : le chapitre n'est pas au programme de cette classe.
  ChapterProgress? of(String classroomId) => states[classroomId];

  @override
  List<Object?> get props => [
    id,
    branchId,
    title,
    periodId,
    author,
    ofSchool,
    lessons,
    startedIn,
    states,
  ];
}

/// Le dernier changement d'ordre, ou l'un des précédents.
class OrderChange extends Equatable {
  final DateTime at;
  final String? by;
  final String? message;

  const OrderChange({required this.at, this.by, this.message});

  @override
  List<Object?> get props => [at, by, message];
}

class ProgrammeDetail extends Equatable {
  final ProgrammeSummary summary;

  /// À renvoyer avec chaque geste : le serveur refuse sur une version dépassée.
  final int revision;
  final String? levelId;
  final String levelName;
  final List<ProgrammeClass> classes;
  final List<ProgrammeBranch> branches;
  final List<ProgrammePeriod> periods;

  /// Dans l'ordre du programme : le numéro d'un chapitre est sa position.
  final List<ProgrammeChapter> chapters;
  final OrderChange? lastChange;

  const ProgrammeDetail({
    required this.summary,
    required this.revision,
    this.levelId,
    this.levelName = '',
    this.classes = const [],
    this.branches = const [],
    this.periods = const [],
    this.chapters = const [],
    this.lastChange,
  });

  String get id => summary.id;

  ProgrammeChapter? chapter(String? id) =>
      chapters.where((c) => c.id == id).firstOrNull;

  int numberOf(ProgrammeChapter chapter) => chapters.indexOf(chapter) + 1;

  ProgrammePeriod? period(String? id) =>
      periods.where((p) => p.id == id).firstOrNull;

  /// Les chapitres par période, période vide comprise ; ceux qui n'en ont
  /// pas viennent en dernier, sous `null`.
  List<(ProgrammePeriod?, List<ProgrammeChapter>)> get byPeriod {
    final loose = [
      for (final c in chapters)
        if (period(c.periodId) == null) c,
    ];
    return [
      for (final p in periods)
        (
          p,
          [
            for (final c in chapters)
              if (c.periodId == p.id) c,
          ],
        ),
      if (loose.isNotEmpty) (null, loose),
    ];
  }

  /// Il reste au moins un chapitre à déplacer.
  bool get canReorder => chapters.length > 1 && chapters.any((c) => !c.started);

  @override
  List<Object?> get props => [
    summary,
    revision,
    levelId,
    levelName,
    classes,
    branches,
    periods,
    chapters,
    lastChange,
  ];
}
