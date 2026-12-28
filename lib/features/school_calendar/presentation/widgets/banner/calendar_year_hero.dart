import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/banner/calendar_week_track.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/banner/calendar_year_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un calendrier ouvert : l'année et ses bornes, le retour à la
/// liste, l'état et la publication, la barre des semaines (année en cours),
/// puis les tuiles.
class CalendarYearHero extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final SchoolCalendar calendar;
  final VoidCallback onBack;
  final ValueChanged<CalendarElement> onOpen;

  const CalendarYearHero({
    super.key,
    required this.state,
    required this.cubit,
    required this.calendar,
    required this.onBack,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final summary = state.summaryOf(calendar);
    final progress = SchoolYearProgress.compute(
      startDate: calendar.startDate,
      endDate: calendar.endDate,
      today: state.today,
      elements: summary.elements,
      rhythm: state.rhythmFor(calendar.yearLabel),
    );
    final weeks = l10n.schoolCalendarWeeksCount(
      SchoolYearProgress.weekCountOf(calendar.startDate, calendar.endDate),
    );
    return AgendaHero(
      eyebrow: l10n.schoolCalendarNewEyebrow,
      title: l10n.schoolCalendarTitleYear(calendar.yearLabel),
      subtitle:
          '${CalendarLabels.weekdayWithYear(context, calendar.startDate)} → '
          '${CalendarLabels.weekdayWithYear(context, calendar.endDate)} · '
          '$weeks',
      action: AgendaHeroAction(
        label: l10n.schoolCalendarAll,
        icon: Icons.arrow_back_rounded,
        onPressed: onBack,
      ),
      blocks: [
        _StateLine(
          calendar: calendar,
          phase: state.phaseOf(calendar),
          today: state.today,
          track: progress == null
              ? null
              : CalendarWeekTrack(
                  progress: progress,
                  startDate: calendar.startDate,
                  endDate: calendar.endDate,
                  marks: [
                    for (final e in summary.shown)
                      if (e.nature == CalendarNature.period) e.startDate,
                  ],
                ),
        ),
        CalendarYearTiles(
          state: state,
          cubit: cubit,
          summary: summary,
          progress: progress,
          onOpen: onOpen,
        ),
      ],
    );
  }
}

/// « En vigueur · Cadre national intégré · Publié le… », et la barre à droite
/// quand elle tient à côté, dessous sinon.
class _StateLine extends StatelessWidget {
  final SchoolCalendar calendar;
  final CalendarPhase phase;
  final DateTime today;
  final Widget? track;

  const _StateLine({
    required this.calendar,
    required this.phase,
    required this.today,
    required this.track,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final when = _when(context, l10n);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final line = Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.tight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AgendaHeroPill(
          CalendarLabels.phase(l10n, phase),
          tone: switch (phase) {
            CalendarPhase.inForce => AgendaPillTone.live,
            CalendarPhase.draft => AgendaPillTone.draft,
            _ => AgendaPillTone.neutral,
          },
        ),
        AgendaHeroPill(
          calendar.hasFramework
              ? l10n.schoolCalendarFrameworkIntegrated
              : l10n.schoolCalendarFrameworkAwaited,
          icon: calendar.hasFramework
              ? Icons.lock_outline
              : Icons.schedule_outlined,
        ),
        if (when != null) Text(when, style: muted),
        if (phase.isReadOnly)
          Text(l10n.schoolCalendarHelpArchived, style: muted),
      ],
    );
    final track = this.track;
    if (track == null) return line;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final room = width - AppDimensions.agdYearStateWidth;
        if (room >= AppDimensions.agdYearTrackMinWidth) {
          return Row(
            children: [
              Expanded(child: line),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: room.clamp(0, AppDimensions.agdYearTrackWidth),
                child: track,
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            line,
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: width < AppBreakpoints.calendarMonthCompactMax
                      ? double.infinity
                      : AppDimensions.agdYearTrackWidth,
                ),
                child: track,
              ),
            ),
          ],
        );
      },
    );
  }

  /// « Publié le 24 août 2026 par M. Moke (Directeur) », ou « Modifié il y a
  /// 3 jours » d'un brouillon.
  String? _when(BuildContext context, AppLocalizations l10n) {
    final published = calendar.publishedAt;
    if (phase != CalendarPhase.draft && published != null) {
      final date = CalendarLabels.dayWithYear(context, published);
      final by = CalendarLabels.actor(l10n, calendar.publishedBy);
      return by == null
          ? l10n.schoolCalendarPublishedOn(date)
          : l10n.agdYearPublishedOn(date, by);
    }
    final updated = calendar.updatedAt;
    if (updated == null) return null;
    final days = CalendarDays.between(updated, today);
    return l10n.schoolCalendarModifiedAgo(days < 0 ? 0 : days);
  }
}
