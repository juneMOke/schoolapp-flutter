import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_audience.dart';
import 'package:school_app_flutter/features/communication/domain/entities/announcement_content.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_scope_options.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les communiqués proposés par le calendrier.
abstract final class CalendarFamilyNotice {
  static AnnouncementContent published(
    BuildContext context,
    SchoolCalendar calendar,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return AnnouncementContent(
      title: l10n.agdYearNoticeTitle(calendar.yearLabel),
      body: l10n.agdYearNoticePublished(
        calendar.yearLabel,
        CalendarLabels.weekdayWithYear(context, calendar.startDate),
        CalendarLabels.weekdayWithYear(context, calendar.endDate),
      ),
    );
  }

  /// Une ligne par élément de [told] ; [before] est la version que les
  /// familles connaissaient : ceux qu'elle visait sont prévenus aussi.
  static AnnouncementContent events(
    BuildContext context,
    List<CalendarElement> told,
    CalendarScopeOptions scopes, {
    required String yearLabel,
    CalendarElement? before,
    bool deleted = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    String line(CalendarElement e) {
      final title = CalendarLabels.title(l10n, e);
      final start = CalendarLabels.weekdayWithYear(context, e.startDate);
      final dates = e.startDate == e.endDate
          ? start
          : l10n.agdYearNoticeRange(
              start,
              CalendarLabels.weekdayWithYear(context, e.endDate),
            );
      return deleted
          ? l10n.agdYearNoticeDeleted(title, dates)
          : l10n.agdYearNoticeEvent(title, dates);
    }

    return AnnouncementContent(
      title: told.length == 1
          ? CalendarLabels.title(l10n, told.single)
          : l10n.agdYearNoticeTitle(yearLabel),
      body: told.map(line).join('\n'),
      audience: audience([
        for (final e in told) e.scope,
        if (before != null) before.scope,
      ], scopes),
    );
  }

  /// Les niveaux de l'école que [concerned] vise, réunis. Une portée que
  /// l'école ne sait pas traduire laisse la sélection vide : elle choisit
  /// elle-même, plutôt que d'oublier des familles ou d'écrire à toutes.
  static AnnouncementAudience audience(
    Iterable<CalendarScope> concerned,
    CalendarScopeOptions scopes,
  ) {
    if (concerned.any((scope) => scope is SchoolScope)) {
      return const SchoolAudience();
    }
    final rhythms = {for (final c in scopes.cycles) c.code: c.rhythm};
    final ids = <String>{};
    for (final scope in concerned) {
      final levels = [
        for (final level in scopes.levels)
          if (level.id case final id?)
            if (ClassroomScopeKey(
              cycleCode: level.cycleCode,
              levelCode: level.code,
              rhythm: rhythms[level.cycleCode],
            ).isConcernedBy(scope))
              id,
      ];
      if (levels.isEmpty) return const LevelsAudience([]);
      ids.addAll(levels);
    }
    return LevelsAudience([
      for (final level in scopes.levels)
        if (ids.contains(level.id)) level.id!,
    ]);
  }

  /// Rien de ce que lisent les familles n'a changé : la note seule, ou la
  /// nature, ne se communique pas.
  static bool sameForFamilies(CalendarElement a, CalendarElement b) =>
      a.title == b.title &&
      a.startDate == b.startDate &&
      a.endDate == b.endDate &&
      a.scope == b.scope;
}
