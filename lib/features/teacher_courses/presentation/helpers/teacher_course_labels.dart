import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les mots de Mes cours.
abstract final class TeacherCourseLabels {
  /// « 7e », sur la tuile d'un cours.
  static String level(TeacherCourse course) =>
      course.programme.levelName.split(' ').first;

  /// « 7e CTEB, classes 7A et 7B ».
  static String classes(AppLocalizations l10n, TeacherCourse course) {
    final p = course.programme;
    return l10n.opgClassesOf(
      p.levelName,
      p.classes.length,
      ProgrammeLabels.classes(l10n, p.classes),
    );
  }

  /// « Fractions, leçon 3 sur 5 ».
  static String where(
    AppLocalizations l10n,
    TeacherCourse course,
    ProgrammeClass classroom,
  ) {
    final p = course.programme;
    final progress = p.summary.of(classroom.id);
    if (p.chapters.isEmpty) return l10n.mcrNoChapter;
    final chapter = p.chapter(progress?.currentChapterId);
    if (chapter == null) {
      return (progress?.started ?? false) ? l10n.opgFinished : l10n.opgIdleLong;
    }
    final rank = chapter.lessons.indexWhere(
      (l) => l.id == progress!.currentLessonId,
    );
    return rank < 0
        ? chapter.title
        : l10n.mcrWhere(chapter.title, rank + 1, chapter.lessons.length);
  }

  /// « Prochaine séance demain à 11:10 ».
  static String session(
    BuildContext context,
    NextSession session, {
    required DateTime today,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (session.ongoing) return l10n.mcrNow;
    final start = session.start;
    final time = TimetableDates.clock(start.hour * 60 + start.minute);
    final days = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    return l10n.mcrNext(switch (days) {
      0 => l10n.mcrWhenToday(time),
      1 => l10n.mcrWhenTomorrow(time),
      _ => l10n.mcrWhenDay(TimetableDates.weekdayDay(context, start), time),
    });
  }

  /// « Faite le 4 juin », « En cours ».
  static String lesson(BuildContext context, LessonState state) {
    final l10n = AppLocalizations.of(context)!;
    return switch (state.progress) {
      LessonProgress.done => switch (state.doneOn) {
        final day? => l10n.crsChDoneOn(TimetableDates.day(context, day)),
        null => l10n.mcrLessonDone,
      },
      LessonProgress.ongoing => l10n.opgOngoing,
      LessonProgress.untreated => l10n.mcrLessonAside,
      LessonProgress.coming => l10n.opgComing,
    };
  }

  /// Pourquoi le serveur a refusé un chapitre, et quoi faire.
  static String refusal(AppLocalizations l10n, String? code) =>
      l10n.mcrRefused(switch (code) {
        'SOUS_PERIODE_MISMATCH' => l10n.mcrRefusedPeriod,
        'COURS_NOT_OWNED' => l10n.mcrRefusedCourse,
        _ => l10n.mcrRefusedOther,
      });
}
