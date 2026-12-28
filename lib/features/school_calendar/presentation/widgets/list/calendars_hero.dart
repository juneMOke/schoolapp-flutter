import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/school_year_progress.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero_parts.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_shelf.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/hero_year_line.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/hero_year_tiles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau de la liste : le titre et « Nouveau calendrier », la ligne de
/// l'année en vigueur, ses tuiles. Sans année à montrer, le titre seul.
class CalendarsHero extends StatelessWidget {
  final CalendarsShelf shelf;
  final CalendarsListActions actions;

  /// Faux pendant le chargement et l'erreur : le titre et le bouton.
  final bool ready;

  const CalendarsHero({
    super.key,
    required this.shelf,
    required this.actions,
    required this.ready,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = ready ? shelf.current : null;
    return AgendaHero(
      eyebrow: l10n.agdCalEyebrow,
      title: l10n.schoolCalendarTitle,
      subtitle: l10n.agdCalSubtitle,
      action: shelf.canManage
          ? AgendaHeroAction(
              label: l10n.schoolCalendarNew,
              icon: Icons.add_rounded,
              onPressed: actions.create,
            )
          : null,
      blocks: current == null ? const [] : _blocks(current),
    );
  }

  List<Widget> _blocks(SchoolCalendar current) {
    final state = shelf.state;
    final phase = state.phaseOf(current);
    final elements = state.summaryOf(current).elements;
    final progress = SchoolYearProgress.compute(
      startDate: current.startDate,
      endDate: current.endDate,
      today: state.today,
      elements: elements,
      rhythm: state.rhythmFor(current.yearLabel),
    );
    final draft = phase == CalendarPhase.draft;
    return [
      HeroYearLine(
        calendar: current,
        phase: phase,
        progress: progress,
        today: state.today,
        onOpen: () => actions.open(current),
        onPublish: draft && shelf.canManage
            ? () => actions.publish(current)
            : null,
        onDelete: draft && shelf.canDelete(current)
            ? () => actions.deleteDraft(current)
            : null,
      ),
      if (progress != null)
        HeroYearTiles(
          progress: progress,
          elements: elements,
          today: state.today,
          toVerify: shelf.canSeeDrafts ? shelf.toVerify : null,
          onElement: (e) => actions.openElement(current, e),
          onVerify: (c) => actions.open(c, verifyOnly: true),
        ),
    ];
  }
}
