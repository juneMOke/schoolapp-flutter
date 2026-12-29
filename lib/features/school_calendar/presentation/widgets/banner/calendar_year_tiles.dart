import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/calendar_summary.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_cubit.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/helpers/calendar_labels.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les tuiles du bandeau : Période et Prochaine échéance dans l'année, puis
/// Cadre national, Internes et À vérifier, qui filtrent.
class CalendarYearTiles extends StatelessWidget {
  final SchoolCalendarState state;
  final SchoolCalendarCubit cubit;
  final CalendarSummary summary;
  final SchoolYearProgress? progress;
  final ValueChanged<CalendarElement> onOpen;

  const CalendarYearTiles({
    super.key,
    required this.state,
    required this.cubit,
    required this.summary,
    required this.progress,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progress = this.progress;
    final verify = summary.toVerifyCount;
    return AgendaHeroTiles(
      tiles: [
        if (progress != null) ...[
          _period(context, l10n, progress),
          _deadline(l10n, progress),
        ],
        AgendaHeroTile(
          icon: Icons.lock_outline,
          label: l10n.schoolCalendarNationalFramework,
          count: summary.nationalCount,
          detail: l10n.agdYearImposed(summary.nationalCount),
          lead: progress == null,
          selected: state.source == CalendarSourceFilter.national,
          onTap: () => _source(CalendarSourceFilter.national),
        ),
        AgendaHeroTile(
          icon: Icons.edit_outlined,
          label: l10n.agdYearInternals,
          count: summary.schoolCount,
          detail: l10n.agdYearAddedBySchool(summary.schoolCount),
          selected: state.source == CalendarSourceFilter.school,
          onTap: () => _source(CalendarSourceFilter.school),
        ),
        if (verify > 0)
          AgendaHeroTile(
            icon: Icons.warning_amber_rounded,
            label: l10n.schoolCalendarToVerify,
            count: verify,
            detail: l10n.agdYearCarried,
            valueColor: AppColors.agendaHeroGold,
            selected: state.verifyOnly,
            onTap: () => cubit.setVerifyOnly(!state.verifyOnly),
          ),
      ],
    );
  }

  /// Retoucher la tuile active rend tout.
  void _source(CalendarSourceFilter source) => cubit.setSource(
    state.source == source ? CalendarSourceFilter.all : source,
  );

  /// L'examen en cours passe avant « Hors période » : c'est lui qui dit où en
  /// est l'école.
  Widget _period(
    BuildContext context,
    AppLocalizations l10n,
    SchoolYearProgress progress,
  ) {
    final current =
        progress.currentPeriod ??
        [
          for (final e in progress.happeningNow)
            if (e.nature == CalendarNature.exam) e,
        ].firstOrNull;
    return AgendaHeroTile(
      icon: Icons.import_contacts_rounded,
      label: l10n.schoolCalendarPeriod,
      text: current == null
          ? l10n.schoolCalendarOutOfPeriod
          : CalendarLabels.title(l10n, current),
      detail: current == null
          ? l10n.agdYearBetweenPeriods
          : CalendarLabels.dates(context, current),
      lead: true,
    );
  }

  Widget _deadline(AppLocalizations l10n, SchoolYearProgress progress) {
    final next = progress.nextDeadline;
    final days = progress.daysUntilNextDeadline;
    return AgendaHeroTile(
      icon: Icons.event_outlined,
      label: l10n.schoolCalendarNextDeadline,
      text: days == null ? '—' : l10n.agdYearCountdown(days),
      detail: next == null
          ? l10n.agdYearNoDeadline
          : CalendarLabels.title(l10n, next),
      valueColor: next == null ? null : AppColors.agendaHeroGold,
      onTap: next == null ? null : () => onOpen(next),
    );
  }
}
