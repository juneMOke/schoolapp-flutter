import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// État vide de l'emploi du temps : la semaine ([day] nul) ou un jour, avec le
/// prochain jour de cours s'il est connu. [ofTeacher] : la direction regarde
/// celui d'un professeur, le texte ne dit plus « vous ».
class ScheduleResultsEmptyState extends StatelessWidget {
  final Weekday? day;

  /// La date de [day] ; `null` : une semaine type.
  final DateTime? date;
  final bool ofTeacher;
  final DateTime? nextDay;
  final VoidCallback? onNextDay;

  const ScheduleResultsEmptyState({
    super.key,
    this.day,
    this.date,
    this.ofTeacher = false,
    this.nextDay,
    this.onNextDay,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedDay = day;
    if (selectedDay == null) {
      return EteeloEmptyResult(
        medallionIcon: Icons.calendar_month_outlined,
        label: l10n.scheduleEmpty,
        description: ofTeacher
            ? l10n.crsTtEmptyTeacher
            : l10n.scheduleEmptyDescription,
        fullWidthCard: true,
      );
    }
    final spoken = date == null
        ? ScheduleWeekdayLabels.long(l10n, selectedDay)
        : TimetableDates.weekdayDay(context, date!);
    final next = nextDay;
    return EteeloEmptyResult(
      medallionIcon: Icons.event_busy_outlined,
      label: l10n.scheduleEmptyDayTitle,
      description: ofTeacher
          ? l10n.crsTtEmptyDayTeacher(spoken)
          : l10n.scheduleEmptyDayDescription(spoken),
      primaryAction: next == null || onNextDay == null
          ? null
          : EteeloButton.primary(
              label: l10n.crsTtNextDay(
                TimetableDates.weekdayDay(context, next),
              ),
              icon: Icons.arrow_forward_rounded,
              onPressed: onNextDay,
              fullWidth: false,
            ),
      fullWidthCard: true,
    );
  }
}
