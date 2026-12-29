import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';

/// Un examen interne posé **uniquement** sur des jours fériés nationaux est
/// refusé, par l'écran comme par le serveur (`CALENDAR_EXAM_ON_HOLIDAY`).
///
/// Seuls comptent les jours du lundi au samedi, et il en faut au moins un : un
/// examen du seul dimanche passe. Une fenêtre qui déborde du férié (21 → 30
/// décembre, Noël compris) passe aussi : l'écran avertit. Seul un férié de
/// toute l'école compte, comme au serveur (`exam-on-holiday-vectors.json`).
class ExamOnHoliday {
  const ExamOnHoliday._();

  static bool blocks(
    DateTime start,
    DateTime end,
    Iterable<CalendarElement> elements,
  ) {
    final holidays = [
      for (final e in elements)
        if (e.isNational &&
            e.nature == CalendarNature.publicHoliday &&
            e.scope is SchoolScope)
          e,
    ];
    if (holidays.isEmpty) return false;
    var schoolDays = 0;
    for (
      var day = CalendarDays.of(start);
      !day.isAfter(CalendarDays.of(end));
      day = CalendarDays.addDays(day, 1)
    ) {
      if (day.weekday == DateTime.sunday) continue;
      schoolDays++;
      if (!holidays.any((h) => h.covers(day))) return false;
    }
    return schoolDays > 0;
  }
}
