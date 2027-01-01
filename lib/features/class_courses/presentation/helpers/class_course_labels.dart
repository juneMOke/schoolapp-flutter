import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/features/class_courses/domain/entities/class_courses.dart';
import 'package:school_app_flutter/features/class_courses/domain/repositories/class_courses_repository.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots d'un cours de la classe.
abstract final class ClassCourseLabels {
  static String teacher(AppLocalizations l10n, CourseTeacher teacher) =>
      l10n.tjnCivility(teacher.sex ?? '', teacher.name);

  static String hours(AppLocalizations l10n, ClassCourse course) =>
      switch (course.hours) {
        final hours? => l10n.occHoursShort(hours),
        null => l10n.occHoursUnset,
      };

  /// Où en est le placement ; nul : ses heures ne sont pas fixées.
  static String? placement(AppLocalizations l10n, ClassCourse course) {
    final hours = course.hours;
    final placed = course.placed;
    if (hours == null) return null;
    if (placed == 0) return l10n.occNonePlaced;
    return placed >= hours ? l10n.occAllPlaced : l10n.occPlaced(placed, hours);
  }

  /// « Lun 09:10 ».
  static String session(BuildContext context, CourseSession session) {
    // Le 1er janvier 2024 est un lundi.
    final day = TimetableDates.weekday(
      context,
      DateTime(2024, 1, session.weekday),
    );
    return '${day.substring(0, 3)} ${session.start}';
  }

  /// « Arrêté le 5 janvier », au jour de l'école.
  static String? stopped(BuildContext context, ClassCourse course) =>
      switch (course.stoppedAt) {
        final at? => AppLocalizations.of(
          context,
        )!.occStoppedOn(TimetableDates.day(context, SchoolTime.today(at))),
        null => null,
      };

  static String programme(AppLocalizations l10n, ClassCourse course) => [
    l10n.occChapters(course.chapters),
    if (course.chapters > 0)
      course.progress == null
          ? l10n.occNotStarted
          : l10n.occSeen(course.progress!),
  ].join(', ');

  static String failure(AppLocalizations l10n, Failure failure) =>
      switch (CourseRefusal.of(failure)) {
        CourseRefusal.changed => l10n.occErrChanged,
        CourseRefusal.teacher => l10n.occErrTeacher,
        CourseRefusal.hours => l10n.occErrHours,
        CourseRefusal.closing => l10n.occErrClosing,
        _ => switch (CourseErrorType.of(failure)) {
          CourseErrorType.network => l10n.occErrOffline,
          CourseErrorType.forbidden => l10n.occErrForbidden,
          _ => l10n.occErrServer,
        },
      };
}
