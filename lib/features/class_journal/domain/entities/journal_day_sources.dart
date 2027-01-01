import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';

/// Les libellés d'un cours du professeur.
class JournalCourse {
  final String subjectLabel;
  final String classroomLabel;
  final String? classroomId;

  const JournalCourse({
    required this.subjectLabel,
    required this.classroomLabel,
    this.classroomId,
  });
}

/// Une leçon d'un chapitre, dans la classe de la séance.
class JournalLessonRef extends Equatable {
  final String id;
  final String title;
  final String? goal;

  /// Faite, ou laissée de côté : elle n'est plus à prévoir.
  final bool settled;

  const JournalLessonRef({
    required this.id,
    required this.title,
    this.goal,
    this.settled = false,
  });

  @override
  List<Object?> get props => [id, title, goal, settled];
}

/// Un chapitre tel que l'étiquette le montre : son numéro (rang dans le
/// programme, à partir de 1) et son titre.
class JournalChapterRef extends Equatable {
  final String id;
  final int number;
  final String title;

  /// Ses leçons, dans l'ordre ; vide quand la tablette ne les a pas.
  final List<JournalLessonRef> lessons;

  const JournalChapterRef({
    required this.id,
    required this.number,
    required this.title,
    this.lessons = const [],
  });

  /// La leçon à faire : la première qui n'est ni faite ni laissée de côté.
  JournalLessonRef? get nextLesson =>
      lessons.where((l) => !l.settled).firstOrNull;

  JournalLessonRef? lesson(String? id) =>
      lessons.where((l) => l.id == id).firstOrNull;

  @override
  List<Object?> get props => [id, number, title, lessons];
}

/// Tout ce qu'il faut, déjà lu sur la tablette, pour composer une page.
class JournalDaySources {
  /// L'emploi du temps actuel du professeur, tous créneaux de l'école.
  final WeeklyTimetable timetable;

  /// Les cours du professeur, par id — libellés d'une séance qui n'est plus à
  /// l'emploi du temps.
  final Map<String, JournalCourse> courses;

  /// Toutes les entrées de ses cours.
  final List<JournalEntry> entries;

  /// Les chapitres cités par ces entrées, par id. Absent : chapitre supprimé,
  /// la séance se lit hors programme.
  final Map<String, JournalChapterRef> chapters;
  final JournalCalendar calendar;

  /// Par cours, le chapitre à enseigner : celui en cours, sinon le premier
  /// qui reste à voir.
  final Map<String, JournalChapterRef> planned;

  /// Les classes du professeur, dans l'ordre qui fixe leur couleur.
  final List<String> classOrder;
  final JournalFillRule rule;

  const JournalDaySources({
    required this.timetable,
    required this.courses,
    required this.entries,
    required this.chapters,
    required this.calendar,
    this.planned = const {},
    this.classOrder = const [],
    this.rule = const JournalFillRule(),
  });

  /// Les mêmes sources, avec la séance qu'on vient d'écrire.
  JournalDaySources withEntry(JournalEntry entry) => JournalDaySources(
    timetable: timetable,
    courses: courses,
    entries: [
      for (final e in entries)
        if (e.id != entry.id) e,
      entry,
    ],
    chapters: chapters,
    calendar: calendar,
    planned: planned,
    classOrder: classOrder,
    rule: rule,
  );
}
