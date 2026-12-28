import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/days_between.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les tuiles de l'année : En ce moment, Période, Prochaine échéance, À
/// vérifier. Sous 760, « À vérifier » se lit sur la carte du brouillon.
class HeroYearTiles extends StatelessWidget {
  final SchoolYearProgress progress;
  final List<CalendarElement> elements;
  final DateTime today;

  /// `null` : le compte ne voit aucun brouillon, pas de tuile.
  final List<({SchoolCalendar calendar, int count})>? toVerify;
  final ValueChanged<CalendarElement> onElement;
  final ValueChanged<SchoolCalendar> onVerify;

  const HeroYearTiles({
    super.key,
    required this.progress,
    required this.elements,
    required this.today,
    required this.toVerify,
    required this.onElement,
    required this.onVerify,
  });

  @override
  Widget build(BuildContext context) => AgendaHeroTiles(
    minTileWidth: AppDimensions.agdCalTileMin,
    tiles: [
      _now(context),
      _period(context),
      _deadline(context),
      if (toVerify != null && !AgendaHero.isNarrow(context)) _verify(context),
    ],
  );

  /// Ce qui couvre aujourd'hui, le plus important d'abord.
  List<CalendarElement> get _today => [
    for (final e in DaysBetween.compute(
      from: today,
      to: today,
      elements: elements,
    ).single.elements)
      if (e.nature != CalendarNature.period) e,
  ];

  Widget _now(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final now = _today;
    final first = now.firstOrNull;
    final others = now.length - 1;
    return AgendaHeroTile(
      lead: true,
      icon: Icons.schedule_rounded,
      label: l10n.schoolCalendarNow,
      text:
          first?.title ??
          (today.weekday == DateTime.sunday
              ? l10n.agdCalNoClasses
              : l10n.schoolCalendarNormalClasses),
      detail: first == null
          ? CalendarLabels.weekdayDay(context, today)
          : [
              compactRange(context, first.startDate, first.endDate),
              if (others > 0) l10n.agdCalMore(others),
            ].join(' · '),
      onTap: first == null ? null : () => onElement(first),
    );
  }

  Widget _period(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final period = progress.currentPeriod;
    final subs = [
      for (final e in elements)
        if (e.subPeriodRank != null) e,
    ];
    // Entre deux périodes, l'examen en cours dit mieux où l'on en est.
    final exam = period != null
        ? null
        : _today.where((e) => e.nature == CalendarNature.exam).firstOrNull;
    if (exam != null) {
      return AgendaHeroTile(
        icon: Icons.import_contacts_rounded,
        label: l10n.schoolCalendarPeriod,
        text: exam.title,
        detail: l10n.schoolCalendarUntil(
          CalendarLabels.shortDay(context, exam.endDate),
        ),
        onTap: () => onElement(exam),
      );
    }
    final between =
        subs.any((e) => e.endDate.isBefore(today)) &&
        subs.any((e) => e.startDate.isAfter(today));
    return AgendaHeroTile(
      icon: Icons.import_contacts_rounded,
      label: l10n.schoolCalendarPeriod,
      text:
          CalendarLabels.period(l10n, period) ?? l10n.schoolCalendarOutOfPeriod,
      detail: period != null
          ? l10n.schoolCalendarUntil(
              CalendarLabels.shortDay(context, period.endDate),
            )
          : between
          ? l10n.agdCalBetweenPeriods
          : l10n.agdCalNoPeriodToday,
    );
  }

  Widget _deadline(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final next = progress.nextDeadline;
    final days = progress.daysUntilNextDeadline;
    return AgendaHeroTile(
      icon: Icons.edit_calendar_outlined,
      label: l10n.schoolCalendarNextDeadline,
      text: next == null || days == null ? '—' : l10n.agdCalDaysLeft(days),
      detail: next?.title ?? l10n.agdCalNoDeadline,
      valueColor: next == null ? null : AppColors.agendaHeroGold,
      onTap: next == null ? null : () => onElement(next),
    );
  }

  Widget _verify(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final drafts = toVerify!;
    final count = drafts.fold(0, (n, d) => n + d.count);
    final nextYear = drafts.every((d) => d.calendar.startDate.isAfter(today));
    return AgendaHeroTile(
      icon: Icons.warning_amber_rounded,
      label: l10n.schoolCalendarToVerify,
      count: count,
      valueColor: count > 0 ? AppColors.agendaHeroGold : null,
      detail: count == 0
          ? l10n.agdCalNothingToVerify
          : l10n.agdCalToVerifyDetail(nextYear ? 'next' : 'now', count),
      onTap: count == 0 ? null : () => onVerify(drafts.first.calendar),
    );
  }
}

/// « 21 → 30 déc. » dans un même mois, « 31 déc. → 10 janv. » sinon ; un seul
/// jour : « mardi 30 juin ».
String compactRange(BuildContext context, DateTime start, DateTime end) {
  if (start.year != end.year || start.month != end.month || start == end) {
    return CalendarLabels.range(context, start, end);
  }
  final first = CalendarLabels.shortDay(context, start);
  final last = CalendarLabels.shortDay(context, end);
  // Le mois s'écrit après le jour en français, avant en anglais.
  return first.startsWith(RegExp(r'\d'))
      ? '${start.day} → $last'
      : '$first → ${end.day}';
}
