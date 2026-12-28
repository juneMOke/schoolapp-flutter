import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_periods.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_segmented.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_legend.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/calendar/calendar_month_nav.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte d'outils : la vue, le mois, la source, le rythme (si l'école en a
/// deux) et les gestes ([actions]), puis la légende-filtre. En [compact]
/// (téléphone) chaque réglage prend sa ligne, « Mois » devient « Agenda », et
/// les gestes vivent hors de la carte.
class CalendarToolbar extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final Widget? actions;
  final bool compact;

  const CalendarToolbar({
    super.key,
    required this.state,
    required this.cubit,
    this.actions,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.agdYearToolsPad,
      vertical: AppSpacing.sm,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.agdYearToolsRadius),
      border: Border.all(color: AppColors.border),
      boxShadow: AppElevation.shadowRaised,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        LayoutBuilder(
          builder: (context, constraints) =>
              _controls(context, constraints.maxWidth),
        ),
        CalendarLegend(
          elements: CalendarPeriods.finest(state.sourcedElements),
          hidden: state.hiddenNatures,
          onToggle: cubit.toggleNature,
          compact: compact,
        ),
      ],
    ),
  );

  Widget _controls(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final view = AgendaSegmented<CalendarView>(
      value: state.view,
      onChanged: cubit.setView,
      semanticLabel: l10n.schoolCalendarNewEyebrow,
      accent: AppColors.terreCuite,
      segments: [
        AgendaSegment(
          CalendarView.year,
          l10n.schoolCalendarViewYear,
          icon: Icons.grid_view_outlined,
        ),
        AgendaSegment(
          CalendarView.month,
          compact ? l10n.agdYearViewAgenda : l10n.schoolCalendarViewMonth,
          icon: Icons.calendar_today_outlined,
        ),
        AgendaSegment(
          CalendarView.list,
          l10n.schoolCalendarViewList,
          icon: Icons.format_list_bulleted_rounded,
        ),
      ],
    );
    final nav = state.view == CalendarView.month && state.month != null
        ? CalendarMonthNav(state: state, cubit: cubit, expand: compact)
        : null;
    final source = AgendaSegmented<CalendarSourceFilter>(
      value: state.source,
      onChanged: cubit.setSource,
      semanticLabel: l10n.schoolCalendarSource,
      segments: [
        AgendaSegment(CalendarSourceFilter.all, l10n.schoolCalendarSourceAll),
        AgendaSegment(
          CalendarSourceFilter.national,
          l10n.schoolCalendarSourceNational,
          icon: Icons.lock_outline,
        ),
        AgendaSegment(
          CalendarSourceFilter.school,
          l10n.schoolCalendarSourceSchool,
          icon: Icons.edit_outlined,
        ),
      ],
    );
    final rhythms = state.rhythmsOf(state.openYear);
    final rhythm = rhythms.length < 2
        ? null
        : AgendaSegmented<PeriodRhythm>(
            value: state.rhythmFor(state.openYear) ?? rhythms.first,
            onChanged: cubit.setRhythm,
            semanticLabel: l10n.schoolCalendarPeriod,
            segments: [
              AgendaSegment(
                PeriodRhythm.semester,
                l10n.schoolCalendarRhythmSemesters,
              ),
              AgendaSegment(
                PeriodRhythm.trimester,
                l10n.schoolCalendarRhythmTrimesters,
              ),
            ],
          );
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [view, source, ?rhythm, ?nav],
      );
    }
    if (width >= AppBreakpoints.detailCompactMax) {
      return _spread([
        _group([view, ?nav, source, ?rhythm]),
        ?actions,
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _group([view, ?nav]),
        _spread([
          _group([source, ?rhythm]),
          ?actions,
        ]),
      ],
    );
  }

  Widget _group(List<Widget> children) => Wrap(
    spacing: AppSpacing.sm + AppSpacing.xs / 2,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );

  Widget _spread(List<Widget> children) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.sm,
    children: children,
  );
}
