import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_row_motion.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_element.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/calendar_enums.dart';
import 'package:school_app_flutter/features/school_calendar/domain/entities/school_calendar.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/bloc/school_calendar_state.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/appointments_timeline.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendar_card.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_hero.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_actions.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_skeleton.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_list_states.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_section.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/list/calendars_shelf.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La liste des calendriers : le bandeau et l'année en vigueur, la frise des
/// prochains rendez-vous, « À venir », puis les « Archives » repliées. Le
/// bandeau reste posé pendant le chargement et l'erreur.
class CalendarsListView extends StatefulWidget {
  final SchoolCalendarState state;
  final CalendarsListActions actions;
  final bool online;

  /// Le compte voit les brouillons (un droit d'écriture, K10).
  final bool canSeeDrafts;

  /// Le droit de publier ; hors ligne, ses gestes disparaissent.
  final bool canPublish;

  /// La dernière synchronisation, dite hors ligne.
  final DateTime? lastSync;

  /// Le brouillon qui vient d'être supprimé : sa carte sort.
  final String? leavingId;

  const CalendarsListView({
    super.key,
    required this.state,
    required this.actions,
    this.online = true,
    this.canSeeDrafts = false,
    this.canPublish = false,
    this.lastSync,
    this.leavingId,
  });

  @override
  State<CalendarsListView> createState() => _CalendarsListViewState();
}

class _CalendarsListViewState extends State<CalendarsListView> {
  bool _showArchives = false;

  SchoolCalendarState get _state => widget.state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final canManage = widget.canPublish && widget.online;
    final shelf = CalendarsShelf(
      _state,
      canSeeDrafts: widget.canSeeDrafts,
      canManage: canManage,
    );
    final ready = _state.status == SchoolCalendarStatus.ready;
    final body = switch (_state.status) {
      SchoolCalendarStatus.loading => [
        CalendarsListSkeleton(semanticsLabel: l10n.schoolCalendarLoading),
      ],
      SchoolCalendarStatus.failure => [
        CalendarsListError(
          failure: _state.failure ?? const StorageFailure(),
          onRetry: widget.actions.retry,
        ),
      ],
      SchoolCalendarStatus.ready => _ready(l10n, shelf),
    };
    return DashboardMotionScope(
      motion: DashboardMotion.v21,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          CalendarsHero(
            key: const ValueKey('hero'),
            shelf: shelf,
            actions: widget.actions,
            ready: ready,
          ),
          ...body,
        ],
      ),
    );
  }

  List<Widget> _ready(AppLocalizations l10n, CalendarsShelf shelf) {
    final current = shelf.current;
    final upcoming = shelf.upcoming;
    final archives = shelf.archives;
    final steps =
        current == null || _state.phaseOf(current) == CalendarPhase.ended
        ? const <CalendarElement>[]
        : AppointmentsTimeline.pick(
            _state.summaryOf(current).elements,
            _state.today,
          );
    final tip = current == null ? null : shelf.duplicateTarget(current);
    return [
      if (!widget.online) CalendarsOfflineNotice(lastSync: widget.lastSync),
      if (widget.online && _state.library.partial)
        CalendarsPartialNotice(onRetry: widget.actions.retry),
      if (widget.canSeeDrafts && _state.orphans.isNotEmpty)
        CalendarsOrphansNotice(
          records: _state.orphans,
          onDismiss: widget.actions.dismissOrphans,
        ),
      if (shelf.visible.isEmpty)
        CalendarsEmpty(
          year: shelf.thisYear,
          onCreate: shelf.canManage
              ? () => widget.actions.create(year: shelf.thisYear)
              : null,
        ),
      if (current != null && steps.isNotEmpty)
        EtRiseIn(
          delay: AppMotion.panelStep * 2,
          child: AppointmentsTimeline(
            yearLabel: current.yearLabel,
            elements: steps,
            today: _state.today,
            onOpen: (e) => widget.actions.openElement(current, e),
          ),
        ),
      if (upcoming.isNotEmpty)
        _section(
          CalendarsSectionTitle(
            title: l10n.schoolCalendarFutureSection,
            count: upcoming.length,
          ),
          CalendarsGrid(children: _cards(shelf, upcoming)),
        ),
      if (archives.isNotEmpty)
        _section(
          CalendarsSectionTitle(
            title: l10n.schoolCalendarArchiveSection,
            count: archives.length,
            expanded: _showArchives,
            onToggle: () => setState(() => _showArchives = !_showArchives),
          ),
          EteeloDisclosure(
            open: _showArchives,
            child: CalendarsGrid(children: _cards(shelf, archives)),
          ),
        ),
      if (current != null && tip != null)
        CalendarsDuplicateTip(
          sourceYear: current.yearLabel,
          targetYear: tip,
          onDuplicate: () => widget.actions.duplicate(current),
        ),
    ];
  }

  Widget _section(Widget title, Widget body) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [title, body],
  );

  List<Widget> _cards(CalendarsShelf shelf, List<SchoolCalendar> calendars) => [
    for (final (i, c) in calendars.indexed)
      EtRiseIn(
        key: ValueKey(c.id),
        delay: AppMotion.panelStep * (i + 1),
        child: EteeloRowLeave(
          leaving: c.id == widget.leavingId,
          child: CalendarCard(
            calendar: c,
            phase: _state.phaseOf(c),
            summary: _state.summaryOf(c),
            today: _state.today,
            showToVerify: widget.canSeeDrafts,
            onOpen: () => widget.actions.open(c),
            duplicateYear: shelf.duplicateTarget(c),
            onDuplicate: () => widget.actions.duplicate(c),
            onDelete: shelf.canDelete(c)
                ? () => widget.actions.deleteDraft(c)
                : null,
          ),
        ),
      ),
  ];
}
