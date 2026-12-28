import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_label.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';

/// Le rangement de la liste : le calendrier du bandeau, ceux à venir, les
/// archives, et ce que chacun permet. Aucun texte, aucune mise en page.
class CalendarsShelf {
  final SchoolCalendarState state;

  /// Un brouillon ne se montre qu'avec un droit d'écriture (K10).
  final bool canSeeDrafts;

  /// Créer, dupliquer, publier, supprimer : le droit de publier, en ligne.
  final bool canManage;

  const CalendarsShelf(
    this.state, {
    required this.canSeeDrafts,
    required this.canManage,
  });

  CalendarPhase _phase(SchoolCalendar c) => state.phaseOf(c);

  List<SchoolCalendar> get visible => [
    for (final c in state.library.calendars)
      if (canSeeDrafts || _phase(c) != CalendarPhase.draft) c,
  ];

  /// L'année en vigueur ; à défaut le brouillon de l'année en cours
  /// (décision B) ; à défaut la dernière année terminée, pas encore archivée.
  SchoolCalendar? get current {
    final inForce = state.inForce;
    if (inForce != null) return inForce;
    final draft = canSeeDrafts ? state.currentDraft : null;
    if (draft != null) return draft;
    final ended = [
      for (final c in visible)
        if (_phase(c) == CalendarPhase.ended) c,
    ]..sort((a, b) => b.endDate.compareTo(a.endDate));
    return ended.firstOrNull;
  }

  bool _isPast(SchoolCalendar c) =>
      _phase(c) == CalendarPhase.archived || _phase(c) == CalendarPhase.ended;

  /// Le calendrier du bandeau ne revient pas en carte.
  List<SchoolCalendar> get upcoming => [
    for (final c in visible)
      if (c.id != current?.id && !_isPast(c)) c,
  ]..sort((a, b) => a.yearLabel.compareTo(b.yearLabel));

  List<SchoolCalendar> get archives => [
    for (final c in visible)
      if (c.id != current?.id && _isPast(c)) c,
  ]..sort((a, b) => b.yearLabel.compareTo(a.yearLabel));

  /// L'année scolaire du jour, quel que soit le calendrier connu.
  String get thisYear => SchoolYearLabel.of(name: '', start: state.today);

  /// L'année vers laquelle [c] se duplique : depuis un publié seulement, si
  /// elle est libre et qu'on peut la créer (l'année en cours ou la suivante).
  String? duplicateTarget(SchoolCalendar c) {
    if (!canManage || !c.isPublished) return null;
    final next = c.nextYearLabel;
    if (next == null ||
        state.library.calendars.any((x) => x.yearLabel == next)) {
      return null;
    }
    final now = thisYear;
    return next == now || next == SchoolCalendar.shiftYearLabel(now, 1)
        ? next
        : null;
  }

  /// Seul un brouillon jamais publié se supprime.
  bool canDelete(SchoolCalendar c) =>
      canManage && !c.isPublished && c.publishedAt == null;

  /// Les brouillons qui portent des dates reprises à vérifier, les plus
  /// proches d'abord.
  List<({SchoolCalendar calendar, int count})> get toVerify => [
    for (final c in [?current, ...upcoming])
      if (_phase(c) == CalendarPhase.draft)
        if (state.summaryOf(c).toVerifyCount case final n when n > 0)
          (calendar: c, count: n),
  ];
}
