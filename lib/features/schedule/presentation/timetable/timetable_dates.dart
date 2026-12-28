import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/schedule/domain/services/slot_overlap.dart';
import 'package:school_app_flutter/features/schedule/domain/services/timetable_metrics.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les dates et heures de l'emploi du temps, mois en toutes lettres.
class TimetableDates {
  const TimetableDates._();

  /// « janvier ».
  static String month(BuildContext context, DateTime date) =>
      MaterialLocalizations.of(
        context,
      ).formatMonthYear(date).replaceAll('${date.year}', '').trim();

  /// « 11 janvier ».
  static String day(BuildContext context, DateTime date) =>
      '${date.day} ${month(context, date)}';

  /// « lundi 11 janvier ».
  static String weekdayDay(BuildContext context, DateTime date) =>
      '${weekday(context, date).toLowerCase()} ${day(context, date)}';

  /// « Dimanche », « Lundi ».
  static String weekday(BuildContext context, DateTime date) {
    final l10n = AppLocalizations.of(context)!;
    final day = CurrentSession.weekdayOf(date);
    if (day != null) return ScheduleWeekdayLabels.long(l10n, day);
    final name = l10n.calendarWeekdayName('${date.weekday}');
    return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
  }

  /// « Semaine du 11 au 16 janvier », « du 28 décembre au 2 janvier ».
  static String week(BuildContext context, DateTime monday) {
    final saturday = CalendarDays.addDays(monday, 5);
    return AppLocalizations.of(context)!.classTimetableWeekOf(
      monday.month == saturday.month ? '${monday.day}' : day(context, monday),
      day(context, saturday),
    );
  }

  /// « 07:30 », depuis les minutes du jour.
  static String clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// « 07:30 – 08:20 ».
  static String range(MinuteRange range) =>
      '${clock(range.startMinute)} – ${clock(range.endMinute)}';
}
