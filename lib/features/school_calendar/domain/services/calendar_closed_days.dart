import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';

/// Un cycle d'une année : son code et son rythme (`null` si inconnu).
typedef CalendarCycle = ({String code, PeriodRhythm? rhythm});

/// Le jour où **aucun** cycle n'a cours : chaque cycle de l'année est couvert
/// par au moins un férié ou congé qui le concerne, le même pour tous ou non.
///
/// Un congé de niveau ne compte pas, même si tous les niveaux en ont un. Sans
/// cycle connu, seule la portée « l'école » ferme. Même règle que le serveur.
class CalendarClosedDays {
  const CalendarClosedDays._();

  static const _closing = {
    CalendarNature.publicHoliday,
    CalendarNature.holidayBreak,
  };

  /// [elements] : remplacements nationaux déjà résolus.
  static bool closes(
    DateTime day, {
    required Iterable<CalendarElement> elements,
    required Iterable<CalendarCycle> cycles,
  }) {
    final scopes = [
      for (final e in elements)
        if (_closing.contains(e.nature) && e.covers(day)) e.scope,
    ];
    if (scopes.any((scope) => scope is SchoolScope)) return true;
    return cycles.isNotEmpty &&
        cycles.every((cycle) => scopes.any((s) => _concerns(s, cycle)));
  }

  static bool _concerns(CalendarScope scope, CalendarCycle cycle) =>
      switch (scope) {
        SchoolScope() => true,
        CycleScope(:final cycleCode) => cycleCode == cycle.code,
        RhythmScope(:final rhythm) => rhythm == cycle.rhythm,
        LevelScope() || CatalogLevelScope() || UnknownScope() => false,
      };
}
