import 'package:school_app_flutter/features/class_journal/domain/entities/journal_week.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day_sources.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_entry.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_line.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_breaks.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_calendar.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_seance_numbers.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_status_rule.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/time_slot.dart';

/// Compose la page d'un jour.
///
/// Les lignes = les séances de ce jour de la semaine à l'emploi du temps
/// actuel **et** les entrées déjà saisies à cette date. L'emploi du temps ne
/// garde pas d'historique : sans la seconde moitié, un changement d'emploi du
/// temps ferait disparaître des pages déjà écrites. Une entrée vidée, elle,
/// ne ressuscite pas une séance retirée. Une entrée dont le créneau a
/// disparu de la grille reste lisible, en fin de journée.
abstract final class JournalDayComposer {
  static JournalDay compose(
    JournalDaySources sources, {
    required DateTime date,
    required DateTime now,
  }) {
    final rows = sources.timetable.rows;
    final schoolSlots = [for (final row in rows) row.timeSlot];
    final slotById = {for (final s in schoolSlots) s.id: s};
    final slotOrder = {for (final s in schoolSlots) s.id: s.order};
    final onDate = {
      for (final e in sources.entries)
        if (e.date == date) _key(e.coursId, e.timeSlotId): e,
    };
    final numbers = JournalSeanceNumbers.of(
      sources.entries,
      slotOrder: slotOrder,
      rule: sources.rule,
    );

    JournalLine lineOf(
      String timeSlotId,
      String coursId,
      JournalCourse? course, {
      required bool scheduled,
      String? room,
    }) {
      final entry = onDate[_key(coursId, timeSlotId)];
      return JournalLine(
        timeSlotId: timeSlotId,
        slot: slotById[timeSlotId],
        coursId: coursId,
        subjectLabel: course?.subjectLabel ?? '',
        classroomLabel: course?.classroomLabel ?? '',
        room: room,
        classRank: _rankOf(sources, coursId, course),
        planned: sources.planned[coursId],
        entry: entry,
        scheduled: scheduled,
        status: JournalStatusRule.of(
          entry,
          date: date,
          now: now,
          slot: slotById[timeSlotId],
          rule: sources.rule,
        ),
        chapter: _tagOf(entry, sources.chapters, numbers),
      );
    }

    final weekday = JournalCalendar.weekdayOf(date);
    final lines = <JournalLine>[];
    final seen = <String>{};
    for (final row in rows) {
      final cell = weekday == null ? null : row.cellFor(weekday);
      if (cell == null) continue;
      seen.add(_key(cell.coursId, row.timeSlot.id));
      final course = JournalCourse(
        subjectLabel: cell.subjectLabel,
        classroomLabel: cell.classroomLabel,
        classroomId: cell.classroomId,
      );
      lines.add(
        lineOf(
          row.timeSlot.id,
          cell.coursId,
          course,
          scheduled: true,
          room: cell.room,
        ),
      );
    }
    for (final MapEntry(:key, value: entry) in onDate.entries) {
      // Un vidage refusé reste visible : le refus prime.
      if (seen.contains(key) || (entry.isBlank && !entry.isRejected)) continue;
      lines.add(
        lineOf(
          entry.timeSlotId,
          entry.coursId,
          sources.courses[entry.coursId],
          scheduled: false,
        ),
      );
    }
    lines.sort((a, b) => a.order.compareTo(b.order));

    return JournalDay(
      date: date,
      lines: _withBreaks(lines, schoolSlots),
      pageNumber: sources.calendar.pageNumber(date),
      nextCourseDay: sources.calendar.nextCourseDay(date),
      slotOrder: slotOrder,
    );
  }

  /// La semaine du lundi [monday], page par page.
  static JournalWeek week(
    JournalDaySources sources, {
    required DateTime monday,
    required DateTime now,
  }) => JournalWeek(
    monday: monday,
    hasCourses:
        sources.calendar.courseDays.isNotEmpty || sources.entries.isNotEmpty,
    days: [
      for (var i = 0; i < Weekday.values.length; i++)
        compose(
          sources,
          date: DateTime(monday.year, monday.month, monday.day + i),
          now: now,
        ),
    ],
  );

  /// Une classe hors de la liste prend la couleur suivante.
  static int _rankOf(
    JournalDaySources sources,
    String coursId,
    JournalCourse? course,
  ) {
    final id = course?.classroomId ?? sources.courses[coursId]?.classroomId;
    final rank = sources.classOrder.indexOf(id ?? '');
    return rank < 0 ? sources.classOrder.length : rank;
  }

  static String _key(String coursId, String timeSlotId) =>
      '$coursId|$timeSlotId';

  static JournalChapterTag? _tagOf(
    JournalEntry? entry,
    Map<String, JournalChapterRef> chapters,
    Map<String, int> numbers,
  ) {
    final chapter = chapters[entry?.chapitreId];
    if (entry == null || chapter == null) return null;
    return JournalChapterTag(
      number: chapter.number,
      title: chapter.title,
      seanceNo: numbers[entry.id],
      lesson: _lessonOf(entry, chapter),
    );
  }

  /// Une leçon que l'école a retirée du chapitre ne se montre plus.
  static JournalTaggedLesson? _lessonOf(
    JournalEntry entry,
    JournalChapterRef chapter,
  ) {
    final rank = chapter.lessons.indexWhere((l) => l.id == entry.lesson?.id);
    return rank < 0
        ? null
        : (
            rank: rank + 1,
            count: chapter.lessons.length,
            done: entry.lesson!.done,
          );
  }

  static List<JournalLine> _withBreaks(
    List<JournalLine> lines,
    List<TimeSlot> schoolSlots,
  ) => [
    for (var i = 0; i < lines.length; i++)
      switch ((i == 0 ? null : lines[i - 1].slot, lines[i].slot)) {
        (final TimeSlot before, final TimeSlot after) =>
          lines[i].withBreakBefore(
            JournalBreaks.between(schoolSlots, before: before, after: after),
          ),
        _ => lines[i],
      },
  ];
}
