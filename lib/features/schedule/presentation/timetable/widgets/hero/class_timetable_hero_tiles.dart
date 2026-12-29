import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que dit la tuile « Aujourd'hui ».
class TodayFacts {
  /// L'heure de l'école.
  final DateTime wallClock;

  /// `null` le dimanche.
  final TimetableNow? now;
  final DateTime? nextLessonDay;

  const TodayFacts({required this.wallClock, this.now, this.nextLessonDay});
}

/// Les tuiles du bandeau : Aujourd'hui (consultation), Séances, Enseignants
/// (pas au téléphone) et Conflits.
class ClassTimetableHeroTiles extends StatelessWidget {
  final int sessions;
  final int teachers;

  /// `null` : contrôle indisponible.
  final int? conflicts;
  final TodayFacts? today;

  const ClassTimetableHeroTiles({
    super.key,
    required this.sessions,
    required this.teachers,
    required this.conflicts,
    this.today,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final today = this.today;
    final conflicts = this.conflicts;
    final conflictColor = conflicts == null
        ? null
        : conflicts > 0
        ? AppColors.agendaHeroDanger
        : AppColors.agendaHeroOk;
    return AgendaHeroTiles(
      tiles: [
        if (today != null) _today(context, l10n, today),
        AgendaHeroTile(
          icon: Icons.calendar_today_outlined,
          label: l10n.agdTtSessions,
          count: sessions,
          detail: l10n.agdTtPerWeek,
          lead: today == null,
        ),
        if (!AgendaHero.isNarrow(context))
          AgendaHeroTile(
            icon: Icons.group_outlined,
            label: l10n.classTimetableKpiTeachers,
            count: teachers,
            detail: l10n.agdTtInClass,
          ),
        AgendaHeroTile(
          icon: Icons.warning_amber_rounded,
          label: l10n.classTimetableConflictsKpi,
          count: conflicts,
          text: conflicts == null ? '—' : null,
          detail: conflicts == null
              ? l10n.agdTtConflictsUnavailable
              : conflicts > 0
              ? l10n.classTimetableKpiConflictsOpen
              : l10n.agdTtConflictsNone,
          valueColor: conflictColor,
          iconColor: conflictColor,
        ),
      ],
    );
  }

  Widget _today(BuildContext context, AppLocalizations l10n, TodayFacts today) {
    final now = today.now;
    final current = now?.current;
    final next = now?.next;
    final resumption = today.nextLessonDay;
    String comeback(String day) => resumption == null
        ? day
        : l10n.agdTtResumption(
            day,
            TimetableDates.weekdayDay(context, resumption),
          );
    final String text;
    final String detail;
    if (current != null) {
      text = current.subjectLabel ?? '';
      detail = next == null
          ? l10n.agdTtLastSession
          : l10n.classTimetableNext(
              next.subjectLabel ?? '',
              TimetableDates.clock(next.range.startMinute),
            );
    } else if (next != null) {
      text = l10n.classTimetableNoClassNow;
      detail = l10n.classTimetableNext(
        next.subjectLabel ?? '',
        TimetableDates.clock(next.range.startMinute),
      );
    } else {
      text = now != null && now.closedBy == null && now.hadLessons
          ? l10n.classTimetableNoMoreToday
          : l10n.classTimetableNoClassToday;
      detail = comeback(
        now?.closedBy?.title ??
            TimetableDates.weekday(context, today.wallClock),
      );
    }
    return AgendaHeroTile(
      icon: Icons.schedule_outlined,
      label: current == null
          ? l10n.agdTtToday
          : l10n.classTimetableNowAt(
              TimetableDates.clock(current.range.startMinute),
            ),
      text: text,
      detail: detail,
      lead: true,
    );
  }
}
