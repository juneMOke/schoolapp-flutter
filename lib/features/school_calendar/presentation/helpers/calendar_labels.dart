import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_actor.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_refusal.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les textes du calendrier scolaire qui se composent (dates, portées,
/// périodes), écrits une fois.
class CalendarLabels {
  const CalendarLabels._();

  static String nature(AppLocalizations l10n, CalendarNature nature) =>
      l10n.schoolCalendarNature(nature.wire);

  static String natureShort(AppLocalizations l10n, CalendarNature nature) =>
      l10n.schoolCalendarNatureShort(nature.wire);

  static String phase(AppLocalizations l10n, CalendarPhase phase) =>
      l10n.schoolCalendarPhase(phase.wire);

  /// « 9 → 10 juin » ; un seul jour : « mardi 30 juin ».
  static String dates(
    BuildContext context,
    CalendarElement element, {
    bool year = false,
  }) => range(context, element.startDate, element.endDate, year: year);

  /// Un mois commun ne se dit qu'une fois (« 21 → 30 déc. ») ; [year] ajoute
  /// l'année de la fin (« 31 déc. → 2 janv. 2027 »).
  static String range(
    BuildContext context,
    DateTime start,
    DateTime end, {
    bool year = false,
  }) {
    String last(String text) => year ? '$text ${end.year}' : text;
    if (start == end) return last(weekdayDay(context, start));
    final sameMonth = start.year == end.year && start.month == end.month;
    final dayFirst = shortDay(context, start).startsWith('${start.day}');
    final from = sameMonth && dayFirst
        ? '${start.day}'
        : shortDay(context, start);
    return last('$from → ${shortDay(context, end)}');
  }

  /// « 1 sept. 2025 → 3 juil. 2026 » : les bornes d'une année, avec l'année.
  static String yearRange(BuildContext context, DateTime start, DateTime end) =>
      '${dayWithYear(context, start)} → ${dayWithYear(context, end)}';

  /// « 25 août 2025 » : sans le jour de la semaine.
  static String dayWithYear(BuildContext context, DateTime day) {
    final dates = MaterialLocalizations.of(context);
    return '${dates.formatShortMonthDay(day)} ${dates.formatYear(day)}';
  }

  /// « lundi 1 sept. 2025 » : avec le jour de la semaine et l'année.
  static String weekdayWithYear(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    return '${l10n.calendarWeekdayName('${day.weekday}')} '
        '${dayWithYear(context, day)}';
  }

  /// « Dimanche 27 décembre ».
  static String weekdayLong(BuildContext context, DateTime day) {
    final name = AppLocalizations.of(
      context,
    )!.calendarWeekdayName('${day.weekday}');
    return '${name[0].toUpperCase()}${name.substring(1)} '
        '${dayLong(context, day)}';
  }

  /// « mardi 9 juin » : le jour touché, sans l'année.
  static String weekdayDay(BuildContext context, DateTime day) {
    final l10n = AppLocalizations.of(context)!;
    return '${l10n.calendarWeekdayName('${day.weekday}')} '
        '${shortDay(context, day)}';
  }

  /// « Décembre 2026 ».
  static String month(BuildContext context, DateTime month) {
    final raw = MaterialLocalizations.of(context).formatMonthYear(month);
    return raw.isEmpty ? raw : '${raw[0].toUpperCase()}${raw.substring(1)}';
  }

  /// « 27 décembre » : le jour et le mois en toutes lettres.
  static String dayLong(BuildContext context, DateTime day) {
    final dates = MaterialLocalizations.of(context);
    final month = dates
        .formatMonthYear(day)
        .replaceAll(dates.formatYear(day), '')
        .trim();
    return shortDay(context, day).startsWith('${day.day}')
        ? '${day.day} $month'
        : '$month ${day.day}';
  }

  /// « 15 juin ».
  static String shortDay(BuildContext context, DateTime day) =>
      MaterialLocalizations.of(context).formatShortMonthDay(day);

  static String day(BuildContext context, DateTime day) =>
      MaterialLocalizations.of(context).formatMediumDate(day);

  /// « M. Moke (Directeur) » ; `null` sans nom.
  static String? actor(AppLocalizations l10n, CalendarActor? actor) {
    final name = actor?.name;
    if (name == null) return null;
    final role = l10n.agdYearRoleShort(actor?.role ?? '');
    return role.isEmpty ? name : l10n.agdYearActor(name, role);
  }

  /// Un cycle ou un niveau que l'école n'a pas ne montre jamais son code.
  static String scope(
    AppLocalizations l10n,
    CalendarScope scope,
    CalendarScopeOptions options,
  ) => switch (scope) {
    SchoolScope() => l10n.schoolCalendarScopeSchool,
    CycleScope(:final cycleCode) => switch (options.cycleName(cycleCode)) {
      final name? => l10n.schoolCalendarScopeCycle(name),
      null => l10n.agdScopeElsewhere,
    },
    LevelScope(:final cycleCode, :final levelCode) => switch (options.levelName(
      cycleCode,
      levelCode,
    )) {
      final name? => l10n.schoolCalendarScopeLevel(name),
      null => l10n.agdScopeElsewhere,
    },
    RhythmScope(:final rhythm) => l10n.schoolCalendarScopeRhythm(rhythm.wire),
    CatalogLevelScope(:final catalogLevelCodes) => _catalog(l10n, {
      for (final l in options.levels)
        if (catalogLevelCodes.contains(l.code)) l.name,
    }),
    UnknownScope() => l10n.agdScopeElsewhere,
  };

  static String _catalog(AppLocalizations l10n, Set<String> names) =>
      names.isEmpty
      ? l10n.agdScopeElsewhere
      : l10n.schoolCalendarScopeCatalog(names.join(', '));

  /// « P4 · 2e semestre » (A2 de la spec).
  static String? period(AppLocalizations l10n, CalendarElement? element) {
    final rank = element?.subPeriodRank;
    if (element == null || rank == null) return null;
    return l10n.schoolCalendarPeriodLabel(
      rank,
      '${element.periodOrder}',
      element.rhythm?.wire ?? PeriodRhythm.semester.wire,
    );
  }

  /// Le nom d'un élément tel que le calendrier le montre : « P1 · 1er
  /// semestre » pour une sous-période, sinon son intitulé.
  static String title(AppLocalizations l10n, CalendarElement element) =>
      period(l10n, element) ?? element.title;

  /// L'infobulle d'un élément : « P1 · 1er semestre · 7 sept. → 6 nov. ».
  static String tooltip(BuildContext context, CalendarElement element) =>
      '${title(AppLocalizations.of(context)!, element)} · '
      '${dates(context, element)}';

  /// Le texte d'un refus, par son code ; sinon la raison générique.
  static String failure(AppLocalizations l10n, Failure failure) =>
      failure is CalendarRefusalFailure
      ? l10n.schoolCalendarRefusal(failure.refusal.detailCode)
      : l10n.schoolCalendarRefusal(failure.message);

  static String refusalCode(AppLocalizations l10n, String? code) =>
      l10n.schoolCalendarRefusal(code ?? '');
}
