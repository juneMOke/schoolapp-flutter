import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// ‹ « Décembre 2026 » › dans son rail gris : flèches inactives aux bornes de
/// l'année, « Aujourd'hui » seulement loin du mois du jour. [expand]
/// (téléphone) : toute la largeur, le mois au milieu.
class CalendarMonthNav extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final bool expand;

  const CalendarMonthNav({
    super.key,
    required this.state,
    required this.cubit,
    this.expand = false,
  });

  static const _railInset =
      (AppDimensions.minTouchTarget -
          AppDimensions.agendaSegmentHeight -
          2 * AppDimensions.agendaSegmentPad) /
      2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final calendar = state.calendar!;
    final month = state.month!;
    final start = calendar.startDate;
    final end = calendar.endDate;
    final today = CalendarDays.of(state.today);
    final away =
        CalendarDays.within(today, start, end) &&
        month != DateTime.utc(today.year, today.month);
    final label = Semantics(
      liveRegion: true,
      child: Text(
        CalendarLabels.month(context, month),
        textAlign: TextAlign.center,
        style: AppTypography.titleSmall.copyWith(
          color: AppColors.bleuProfond,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Stack(
      children: [
        const Positioned.fill(
          top: _railInset,
          bottom: _railInset,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.agendaRail,
              borderRadius: BorderRadius.all(
                Radius.circular(AppDimensions.agendaSegmentRailRadius),
              ),
            ),
          ),
        ),
        Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          children: [
            CalendarArrowButton(
              icon: Icons.chevron_left_rounded,
              tooltip: l10n.schoolCalendarPreviousMonth,
              onPressed: month.isAfter(DateTime.utc(start.year, start.month))
                  ? () => cubit.shiftMonth(-1)
                  : null,
            ),
            if (expand)
              Expanded(child: label)
            else
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AppDimensions.agdYearNavLabelMin,
                ),
                child: label,
              ),
            CalendarArrowButton(
              icon: Icons.chevron_right_rounded,
              tooltip: l10n.schoolCalendarNextMonth,
              onPressed: month.isBefore(DateTime.utc(end.year, end.month))
                  ? () => cubit.shiftMonth(1)
                  : null,
            ),
            if (away)
              TextButton(
                onPressed: cubit.showCurrentMonth,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.bleuArdoise,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  textStyle: AppTypography.resultsBannerControl,
                ),
                child: Text(l10n.schoolCalendarToday),
              ),
          ],
        ),
      ],
    );
  }
}

/// Une flèche sur carré blanc de 34 dp, dans une cible de 48.
class CalendarArrowButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const CalendarArrowButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      minimumSize: const Size.square(AppDimensions.minTouchTarget),
      padding: EdgeInsets.zero,
      foregroundColor: AppColors.bleuProfond,
      disabledForegroundColor: AppColors.textMuted,
    ),
    icon: Container(
      width: AppDimensions.agendaSegmentHeight,
      height: AppDimensions.agendaSegmentHeight,
      decoration: BoxDecoration(
        color: onPressed == null
            ? AppColors.agendaRail
            : AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppDimensions.agendaSegmentRadius),
        boxShadow: onPressed == null ? null : AppElevation.shadowKpi,
      ),
      child: Icon(icon, size: AppDimensions.agdYearDayMedallionIcon),
    ),
  );
}
