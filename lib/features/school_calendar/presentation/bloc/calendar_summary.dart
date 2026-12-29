import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_records.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_periods.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_replacements.dart';

/// Les éléments montrés d'un calendrier : le cadre de son année, puis les
/// événements de l'école, remplacements résolus sur la liste entière ;
/// limités au [rhythm] effectif, toutes natures confondues : le cadre réel
/// porte ses examens, congés et proclamations une fois par rythme, et les
/// compterait en double. Les portées école, cycle et niveau restent toujours.
/// Un remplacement refusé à
/// sa création reste montré, marqué, sans masquer l'élément national qu'il
/// visait ; une modification refusée masque toujours (le serveur garde la
/// version acceptée).
///
/// Une seule règle pour le calendrier ouvert et pour les cartes de la liste :
/// les deux comptent les mêmes éléments.
List<CalendarElement> resolveCalendarElements({
  required List<CalendarElement> national,
  required List<SchoolEventRecord> events,
  required PeriodRhythm? rhythm,
}) {
  final resolved = CalendarReplacements.resolveForDisplay(
    [...national, for (final record in events) record.element],
    inert: {
      for (final r in events)
        if (r.isRejectedCreation) r.element.id,
    },
  );
  return [
    for (final e in resolved)
      if (rhythm == null || _isOfRhythm(e, rhythm)) e,
  ];
}

bool _isOfRhythm(CalendarElement element, PeriodRhythm rhythm) =>
    switch (element.scope) {
      RhythmScope(rhythm: final scoped) => scoped == rhythm,
      _ => element.rhythm == null || element.rhythm == rhythm,
    };

/// Ce qu'une carte ou le bandeau de la liste disent d'un calendrier (CAL D5) :
/// ses éléments montrés, nationaux, de l'école, à vérifier, par nature, et
/// les gestes encore sur l'appareil.
class CalendarSummary {
  final List<CalendarElement> elements;
  final int pendingCount;

  const CalendarSummary({required this.elements, this.pendingCount = 0});

  /// Ce qui se compte et se dessine : les sous-périodes (P1 à P4) sans les
  /// semestres ou trimestres qui les contiennent.
  List<CalendarElement> get shown => CalendarPeriods.finest(elements);

  int get nationalCount => shown.where((e) => e.isNational).length;

  int get schoolCount => shown.where((e) => !e.isNational).length;

  int get toVerifyCount => elements.where((e) => e.toVerify).length;

  /// Le nombre d'éléments de chaque nature, sous-périodes comprises.
  int countOf(CalendarNature nature) =>
      shown.where((e) => e.nature == nature).length;
}
