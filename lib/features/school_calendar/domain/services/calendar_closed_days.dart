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

  static const _closing = [
    CalendarNature.publicHoliday,
    CalendarNature.holidayBreak,
  ];

  /// [elements] : remplacements nationaux déjà résolus.
  static bool closes(
    DateTime day, {
    required Iterable<CalendarElement> elements,
    required Iterable<CalendarCycle> cycles,
  }) => closingOf(day, elements: elements, cycles: cycles).isNotEmpty;

  /// Les éléments qui ferment [day], les fériés avant les congés ; vide si au
  /// moins un cycle a cours. Un élément de toute l'école suffit seul ; sinon,
  /// tous ceux qui, ensemble, couvrent les cycles.
  static List<CalendarElement> closingOf(
    DateTime day, {
    required Iterable<CalendarElement> elements,
    required Iterable<CalendarCycle> cycles,
  }) {
    final covering = [
      for (final nature in _closing)
        for (final e in elements)
          if (e.nature == nature && e.covers(day)) e,
    ];
    final school = covering.where((e) => e.scope is SchoolScope).firstOrNull;
    if (school != null) return [school];
    final closed =
        cycles.isNotEmpty &&
        cycles.every((c) => covering.any((e) => _concerns(e.scope, c)));
    if (!closed) return const [];
    return [
      for (final e in covering)
        if (cycles.any((c) => _concerns(e.scope, c))) e,
    ];
  }

  static bool _concerns(CalendarScope scope, CalendarCycle cycle) =>
      switch (scope) {
        SchoolScope() => true,
        CycleScope(:final cycleCode) => cycleCode == cycle.code,
        RhythmScope(:final rhythm) => rhythm == cycle.rhythm,
        LevelScope() || CatalogLevelScope() || UnknownScope() => false,
      };
}
