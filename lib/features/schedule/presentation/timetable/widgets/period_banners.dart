import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/schedule/data/timetable/class_calendar_reader.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/edged_panel.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_nature_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un bandeau par événement qui suspend les cours de la semaine montrée
/// (férié, vacances, examens) ; hors de l'année, « Hors année scolaire ·
/// rentrée le … ».
class PeriodBanners extends StatelessWidget {
  final ClassCalendarWeek week;

  const PeriodBanners({super.key, required this.week});

  static const _closing = {
    CalendarNature.publicHoliday,
    CalendarNature.holidayBreak,
  };

  /// Un événement par bandeau et ses jours de la semaine, lundi à samedi. Un
  /// examen ne compte pas un jour déjà fermé : on n'y passe rien.
  static List<(CalendarElement, int)> eventsOf(ClassCalendarWeek week) {
    final found = <String, (CalendarElement, int)>{};
    for (final day in week.days) {
      if (day.date.weekday == DateTime.sunday) continue;
      for (final e in day.elements) {
        final counts =
            _closing.contains(e.nature) ||
            (e.nature == CalendarNature.exam && !day.isClosed);
        if (counts) found[e.id] = (e, (found[e.id]?.$2 ?? 0) + 1);
      }
    }
    return found.values.toList();
  }

  /// Y a-t-il quelque chose à dire de cette semaine ? Sans aucun calendrier
  /// publié, on ne sait rien de l'année : on se tait.
  static bool speaks(ClassCalendarWeek week) => week.calendar == null
      ? week.schoolHasCalendar
      : eventsOf(week).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (week.calendar == null) {
      final next = week.nextStart;
      return _Banner(
        color: AppColors.textSecondary,
        icon: Icons.event_busy_outlined,
        title: l10n.classTimetableOutOfYear,
        detail: next == null
            ? null
            : l10n.classTimetableNextStart(CalendarLabels.day(context, next)),
      );
    }
    final events = eventsOf(week);
    final schoolDays = week.days
        .where((d) => d.date.weekday != DateTime.sunday)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final (element, count) in events)
          _Banner(
            color: element.nature.tone.tone,
            icon: element.nature.tone.icon,
            title:
                '${l10n.classTimetablePeriodKind(element.nature.wire)} · '
                '${element.title}',
            detail: [
              count >= schoolDays
                  ? l10n.classTimetableWholeWeek
                  : l10n.classTimetablePeriodDays(count),
              element.startDate == element.endDate
                  ? TimetableDates.day(context, element.startDate)
                  : l10n.agdTtFromTo(
                      TimetableDates.day(context, element.startDate),
                      TimetableDates.day(context, element.endDate),
                    ),
              l10n.classTimetableNoClasses,
            ].join(' · '),
          ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String? detail;

  const _Banner({
    required this.color,
    required this.icon,
    required this.title,
    this.detail,
  });

  @override
  Widget build(BuildContext context) => EdgedPanel(
    tone: color,
    radius: AppRadius.brLg,
    edge: AppDimensions.agdTtEdge,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs / 2),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          Container(
            width: AppDimensions.agdTtTile,
            height: AppDimensions.agdTtTile,
            decoration: BoxDecoration(
              color: color,
              borderRadius: AppRadius.brSm,
            ),
            child: Icon(
              icon,
              size: AppDimensions.agdTtStepIcon,
              color: AppColors.textOnDark,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.titleSmall.copyWith(color: color),
                ),
                if (detail case final text?)
                  Text(
                    text,
                    style: AppTypography.labelSmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
