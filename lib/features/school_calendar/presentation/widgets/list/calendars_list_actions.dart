import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';

/// Les gestes de la liste des calendriers, portés par la page.
class CalendarsListActions {
  /// « Nouveau calendrier » ; [year] : l'année choisie d'avance.
  final void Function({String? year}) create;

  /// Ouvre un calendrier ; [verifyOnly] : filtré sur ce qui reste à vérifier.
  final void Function(SchoolCalendar calendar, {bool verifyOnly}) open;
  final void Function(SchoolCalendar calendar, CalendarElement element)
  openElement;
  final ValueChanged<SchoolCalendar> duplicate;
  final ValueChanged<SchoolCalendar> publish;
  final ValueChanged<SchoolCalendar> deleteDraft;
  final VoidCallback retry;
  final VoidCallback dismissOrphans;

  const CalendarsListActions({
    required this.create,
    required this.open,
    required this.openElement,
    required this.duplicate,
    required this.publish,
    required this.deleteDraft,
    required this.retry,
    required this.dismissOrphans,
  });
}
