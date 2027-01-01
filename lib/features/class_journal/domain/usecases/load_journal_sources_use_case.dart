import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academics/domain/repositories/course_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/repositories/journal_repository.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_chapter_refs.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/course_programme/domain/repositories/programme_repository.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';
import 'package:school_app_flutter/features/schedule/domain/repositories/schedule_repository.dart';

/// Tout le journal du professeur, lu **sur la tablette** : son emploi du temps
/// actuel, ses cours, ses entrées, ses programmes. Une semaine se compose
/// ensuite sans rien relire.
class LoadJournalSourcesUseCase {
  final ScheduleRepository _schedule;
  final CourseRepository _courses;
  final JournalRepository _journal;
  final ProgrammeRepository _programme;
  final Future<List<String>> Function() _classOrder;
  final Future<DateTime?> Function() _evaluationRequiredFrom;

  /// Par cours, le programme tel que « Mes cours » le montre : numéros,
  /// leçons, et le chapitre où en est la classe. Un cours absent se lit dans
  /// ses seuls chapitres.
  final Future<Map<String, JournalProgramme>> Function()? _lessons;

  const LoadJournalSourcesUseCase({
    required ScheduleRepository schedule,
    required CourseRepository courses,
    required JournalRepository journal,
    required ProgrammeRepository programme,
    required Future<List<String>> Function() classOrder,
    required Future<DateTime?> Function() evaluationRequiredFrom,
    Future<Map<String, JournalProgramme>> Function()? lessons,
  }) : _schedule = schedule,
       _courses = courses,
       _journal = journal,
       _programme = programme,
       _classOrder = classOrder,
       _evaluationRequiredFrom = evaluationRequiredFrom,
       _lessons = lessons;

  Future<Either<Failure, JournalDaySources>> call(AcademicYear year) async =>
      (await _schedule.getMyTimetable(year.id)).fold(
        (failure) async => Left(failure),
        (timetable) => _read(year, timetable),
      );

  Future<Either<Failure, JournalDaySources>> _read(
    AcademicYear year,
    WeeklyTimetable timetable,
  ) async {
    final courses = await _myCourses();
    final coursIds = {...courses.keys, ..._coursOf(timetable)};
    return (await _journal.entriesOfCours(coursIds)).fold(
      (failure) async => Left(failure),
      (entries) async {
        final known = switch (_lessons) {
          final read? =>
            await _orNull(read) ?? const <String, JournalProgramme>{},
          null => const <String, JournalProgramme>{},
        };
        final programmes = {
          ...await JournalChapterRefs(
            _programme,
          ).of(coursIds.where((c) => !known.containsKey(c)).toSet()),
          for (final c in coursIds) c: ?known[c],
        };
        return Right(
          JournalDaySources(
            timetable: timetable,
            courses: courses,
            entries: entries,
            chapters: {for (final p in programmes.values) ...p.chapters},
            planned: {
              for (final MapEntry(:key, :value) in programmes.entries)
                key: ?value.planned,
            },
            calendar: JournalCalendar(
              courseDays: _courseDays(timetable),
              yearStart: year.startDate,
              yearEnd: year.endDate,
            ),
            classOrder: await _orNull(_classOrder) ?? const [],
            rule: JournalFillRule(
              evaluationRequiredFrom: await _orNull(_evaluationRequiredFrom),
            ),
          ),
        );
      },
    );
  }

  /// Une couleur ou une règle illisible ne coûte pas le journal.
  static Future<T?> _orNull<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } catch (_) {
      return null;
    }
  }

  /// Les libellés des cours du professeur ; sans eux, une séance qui n'est
  /// plus à l'emploi du temps s'affiche sans libellé, rien de plus grave.
  Future<Map<String, JournalCourse>> _myCourses() async =>
      (await _courses.getMyCourses()).fold(
        (_) => const {},
        (summaries) => {
          for (final summary in summaries)
            for (final course in summary.courses)
              if (course.hasId)
                course.id: JournalCourse(
                  subjectLabel: course.label,
                  classroomLabel: summary.classroom.name,
                  classroomId: summary.classroom.id,
                ),
        },
      );

  static Set<Weekday> _courseDays(WeeklyTimetable timetable) => {
    for (final row in timetable.rows)
      for (final MapEntry(:key, :value) in row.cells.entries)
        if (value != null) key,
  };

  static Set<String> _coursOf(WeeklyTimetable timetable) => {
    for (final row in timetable.rows)
      for (final cell in row.cells.values)
        if (cell != null) cell.coursId,
  };
}
