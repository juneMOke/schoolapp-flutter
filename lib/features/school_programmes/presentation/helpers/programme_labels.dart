import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/course_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_refusal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots communs aux écrans des programmes.
abstract final class ProgrammeLabels {
  /// « 7A, 7B et 7C ».
  static String join(AppLocalizations l10n, List<String> names) =>
      names.length < 2
      ? names.join()
      : l10n.crsNwAnd(names.take(names.length - 1).join(', '), names.last);

  static String classes(
    AppLocalizations l10n,
    Iterable<ProgrammeClass> classes,
  ) => join(l10n, [for (final c in classes) ClassroomIdentity.inText(c.name)]);

  /// « 7A et 7B », les classes qui ont commencé ce chapitre.
  static String startedIn(
    AppLocalizations l10n,
    ProgrammeDetail programme,
    ProgrammeChapter chapter,
  ) => classes(
    l10n,
    programme.classes.where((c) => chapter.startedIn.contains(c.id)),
  );

  static String period(AppLocalizations l10n, ProgrammePeriod? period) =>
      period == null
      ? l10n.opgNoPeriod
      : period.name ?? l10n.crsEvPeriod(period.rank);

  /// « 10 juin », au jour de l'école.
  static String day(BuildContext context, DateTime instant) =>
      TimetableDates.day(context, SchoolTime.wallClock(instant));

  /// « 9 leçons, MM1.1 à MM1.9 ».
  static String lessons(AppLocalizations l10n, ProgrammeChapter chapter) {
    final count = l10n.opgLessons(chapter.lessons.length);
    final codes = [for (final l in chapter.lessons) ?l.code];
    return switch (codes.length) {
      0 => count,
      1 => '$count, ${codes.single}',
      _ => l10n.opgLessonCodes(count, codes.first, codes.last),
    };
  }

  /// La couleur d'un domaine, par son rang dans la grille.
  static Color domain(int index) => const [
    AppColors.terreCuite,
    AppColors.bleuArdoise,
    AppColors.vertSavane,
    AppColors.coteDomainPrune,
  ][index % 4];

  /// Pourquoi un geste n'est pas passé.
  static String failure(AppLocalizations l10n, Failure failure) =>
      switch (ProgrammeRefusal.of(failure)) {
        ProgrammeRefusal.changed ||
        ProgrammeRefusal.chapterStarted ||
        ProgrammeRefusal.lessonNotMarked ||
        ProgrammeRefusal.periodUnknown ||
        ProgrammeRefusal.branchUnknown => l10n.opgErrOutdated,
        ProgrammeRefusal.chapterInUse => l10n.opgErrChapterUsed,
        ProgrammeRefusal.chapterDuplicate => l10n.opgErrDuplicate,
        ProgrammeRefusal.chapterOfTeacher => l10n.opgErrOfTeacher,
        ProgrammeRefusal.lessonInUse => l10n.opgErrLessonUsed,
        ProgrammeRefusal.lessonRequired => l10n.opgErrLessons,
        null => switch (CourseErrorType.of(failure)) {
          CourseErrorType.network => l10n.opgErrOffline,
          CourseErrorType.forbidden => l10n.opgErrForbidden,
          CourseErrorType.notFound => l10n.opgErrOutdated,
          _ => l10n.opgErrServer,
        },
      };
}
