import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_day.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_status.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un jour de la semaine : ses séances remplies, et une alerte s'il en manque
/// une passée. Un jour fermé ou sans séance se dit « Pas de cours ».
class JournalDayTile extends StatelessWidget {
  final JournalDay day;
  final bool closed;
  final bool selected;
  final bool narrow;

  /// Une remarque de la direction attend d'être lue.
  final bool unread;
  final VoidCallback onTap;

  const JournalDayTile({
    super.key,
    required this.day,
    required this.closed,
    required this.selected,
    required this.narrow,
    required this.onTap,
    this.unread = false,
  });

  bool get _off => day.isEmpty || closed && day.filledCount == 0;

  bool get _late =>
      !closed &&
      day.lines.any(
        (l) =>
            l.status == JournalStatus.missing ||
            l.status == JournalStatus.rejected,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spoken = TimetableDates.weekdayDay(context, day.date);
    final total = day.lines.length;
    final label = _off
        ? l10n.crsJnDayEmptySpoken(spoken)
        : l10n.crsJnDaySpoken(spoken, day.filledCount, total);
    return CoursHeroChoice(
      selected: selected,
      dashed: _off,
      onTap: onTap,
      semantics: [
        _late ? l10n.crsJnDayLate(label) : label,
        if (unread) l10n.crsRvUnreadSpoken,
      ].join(', '),
      builder: (context, ink, muted) =>
          narrow ? _narrow(l10n, ink, muted) : _wide(l10n, ink, muted, total),
    );
  }

  Widget _narrow(AppLocalizations l10n, Color ink, Color muted) => Column(
    spacing: AppSpacing.xs / 2,
    children: [
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          _weekday(l10n),
          style: AppTypography.labelSmall.copyWith(color: muted),
        ),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${day.date.day}',
          style: AppTypography.titleSmall.copyWith(color: ink),
        ),
      ),
      SizedBox(
        height: AppDimensions.crsJnTileGauge,
        child: unread
            ? DecoratedBox(
                decoration: BoxDecoration(
                  color: selected ? ink : AppColors.crsJnLateOnDark,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(
                  dimension: AppDimensions.crsJnTileGauge,
                ),
              )
            : _off
            ? null
            : _gauge(ink),
      ),
    ],
  );

  Widget _wide(AppLocalizations l10n, Color ink, Color muted, int total) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            spacing: AppSpacing.tight,
            children: [
              Text(
                _weekday(l10n),
                style: AppTypography.labelSmall.copyWith(color: muted),
              ),
              Expanded(
                child: Text(
                  '${day.date.day}',
                  softWrap: false,
                  style: AppTypography.titleSmall.copyWith(color: ink),
                ),
              ),
              if (unread)
                Icon(
                  Icons.mark_chat_unread_outlined,
                  size: AppDimensions.crsMetaIcon,
                  color: selected ? ink : AppColors.crsJnLateOnDark,
                )
              else if (day.isComplete || _late)
                Icon(
                  day.isComplete
                      ? Icons.check_rounded
                      : Icons.error_outline_rounded,
                  size: AppDimensions.crsMetaIcon,
                  color: selected
                      ? ink
                      : day.isComplete
                      ? AppColors.crsJnDoneOnDark
                      : AppColors.crsJnLateOnDark,
                ),
            ],
          ),
          if (!_off) _gauge(ink),
          Text(
            _off ? l10n.crsJnNoClass : '${day.filledCount}/$total',
            style: AppTypography.labelSmall.copyWith(color: muted),
          ),
        ],
      );

  Widget _gauge(Color ink) => ResultsGauge(
    percent: day.filledCount * 100 / day.lines.length,
    color: selected
        ? ink
        : day.isComplete
        ? AppColors.crsJnDoneOnDark
        : _late
        ? AppColors.crsJnLateOnDark
        : AppColors.orDoux,
    track: selected ? AppColors.crsJnGoldTrack : AppColors.calendarBannerVeil,
    height: AppDimensions.crsJnTileGauge,
  );

  /// « Lun », sans le point d'abréviation.
  String _weekday(AppLocalizations l10n) => ScheduleWeekdayLabels.short(
    l10n,
    Weekday.values[day.date.weekday - DateTime.monday],
  ).replaceAll('.', '');
}
