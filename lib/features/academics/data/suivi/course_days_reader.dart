import 'package:dartz/dartz.dart' show Either;
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/schedule/data/teacher/teacher_timetable_reader.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekly_timetable.dart';

/// Les prochains jours où l'enseignant a ce cours, selon son emploi du temps
/// et le calendrier de la classe.
class CourseDaysReader {
  final Future<Either<Failure, WeeklyTimetable>> Function(String yearId) _mine;
  final TeacherTimetableReader _timetable;
  final Future<String?> Function() _currentYearId;

  const CourseDaysReader({
    required Future<Either<Failure, WeeklyTimetable>> Function(String yearId)
    mine,
    required TeacherTimetableReader timetable,
    required Future<String?> Function() currentYearId,
  }) : _mine = mine,
       _timetable = timetable,
       _currentYearId = currentYearId;

  static const _weeksAhead = 4;

  /// À partir du lendemain de [today], jours fermés et d'examen passés. Une
  /// lecture impossible ne propose rien : la date se choisit à la main.
  Future<List<DateTime>> next(
    CourseTracking course,
    DateTime today, {
    int count = 4,
  }) async {
    try {
      final yearId = await _currentYearId();
      if (yearId == null) return const [];
      final grid = (await _mine(
        yearId,
      )).fold<WeeklyTimetable?>((_) => null, (g) => g);
      if (grid == null) return const [];
      final weekdays = {
        for (final row in grid.rows)
          for (final MapEntry(:key, :value) in row.cells.entries)
            if (value?.coursId == course.coursId) key.index + DateTime.monday,
      };
      if (weekdays.isEmpty) return const [];
      final classes = await _timetable.classes({
        course.classroomId,
      }, mine: false);
      final from = DateTime.utc(today.year, today.month, today.day);
      final monday = from.subtract(Duration(days: from.weekday - 1));
      final days = <DateTime>[];
      for (var w = 0; w < _weeksAhead && days.length < count; w++) {
        final start = monday.add(Duration(days: 7 * w));
        final week = (await _timetable.calendars(
          classes,
          start,
        ))[course.classroomId];
        for (final weekday in weekdays.toList()..sort()) {
          final day = start.add(Duration(days: weekday - 1));
          if (!day.isAfter(from) || days.length >= count) continue;
          if (week != null &&
              (week.isOutOfYear(day) ||
                  week.days.any((d) => d.date == day && d.lessonsSuspended))) {
            continue;
          }
          days.add(day);
        }
      }
      return days;
    } catch (_) {
      return const [];
    }
  }
}
