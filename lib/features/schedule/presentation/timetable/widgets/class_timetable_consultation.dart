import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/keyboard/page_action_shortcut.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/device/desktop_platform.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable_cell.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/bloc/class_timetable_cubit.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/shown_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/class_timetable_distribution.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/period_banners.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/popins/session_popin.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/published_week.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/consultation_toolbar.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/week_stepper.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_view_mode.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La version publiée d'une classe : les outils (collés, sauf au téléphone), un
/// bandeau par événement qui suspend les cours, la semaine ou la journée
/// datée, puis la répartition — où survoler un cours le repère et toucher un
/// domaine filtre. Toucher une séance ouvre sa fiche.
class ClassTimetableConsultation extends StatefulWidget {
  final ClassTimetableState state;
  final ClassTimetableCubit cubit;
  final ClassTimetableView view;

  /// « Modifier » et « Copier… », si l'utilisateur peut construire.
  final VoidCallback? onEdit;
  final VoidCallback? onCopy;
  final VoidCallback? onPrint;

  /// « Imprimer » demande le réseau : la pièce vient du serveur.
  final bool online;

  /// L'instant présent (« aujourd'hui », « En cours »).
  final DateTime Function() clock;

  const ClassTimetableConsultation({
    super.key,
    required this.state,
    required this.cubit,
    required this.view,
    this.onEdit,
    this.onCopy,
    this.onPrint,
    this.online = true,
    this.clock = DateTime.now,
  });

  @override
  State<ClassTimetableConsultation> createState() =>
      _ClassTimetableConsultationState();
}

class _ClassTimetableConsultationState
    extends State<ClassTimetableConsultation> {
  Set<String>? _linked;
  String? _domain;
  bool _forward = true;
  late DateTime _monday = widget.cubit.shownWeek;

  @override
  void didUpdateWidget(ClassTimetableConsultation oldWidget) {
    super.didUpdateWidget(oldWidget);
    final monday = widget.cubit.shownWeek;
    if (monday != _monday) {
      _forward = monday.isAfter(_monday);
      _monday = monday;
    }
    // Une autre classe n'a pas forcément ce domaine.
    if (oldWidget.view.classroom.classroomId !=
        widget.view.classroom.classroomId) {
      _domain = null;
      _linked = null;
    }
  }

  void _link(Set<String>? cours) => setState(() => _linked = cours);

  void _open(TimetableCell cell, String? currentId) {
    final view = widget.view;
    final source = view.published
        .where((c) => c.id == cell.sessionId)
        .firstOrNull;
    if (source == null) return;
    unawaited(
      showKubaPopin<void>(
        context,
        SessionPopin(view: view, cell: source, currentId: currentId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = widget.state;
    final cubit = widget.cubit;
    final view = widget.view;
    final calendar = state.calendar;
    final week = ShownWeek.of(
      state: state,
      view: view,
      monday: _monday,
      thisWeek: cubit.thisWeek,
      wallClock: SchoolTime.wallClock(widget.clock()),
      l10n: l10n,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final narrow = width < AppBreakpoints.dataTableCardsMax;
        final mode =
            state.mode ??
            (defaultScheduleViewMode(width) == ScheduleViewMode.day
                ? ClassTimetableMode.day
                : ClassTimetableMode.week);
        final toolbar = ConsultationToolbar(
          mode: mode,
          onMode: cubit.setMode,
          narrow: narrow,
          online: widget.online,
          published: view.header?.isPublished ?? false,
          onPrint: widget.onPrint,
          onCopy: widget.onCopy,
          onEdit: widget.onEdit,
          week: WeekStepper(
            monday: _monday,
            thisWeek: cubit.thisWeek,
            resumption: state.resumption,
            expand: narrow,
            onShift: (delta) => unawaited(cubit.shiftWeek(delta)),
            onWeek: (monday) => unawaited(cubit.setWeek(monday)),
          ),
        );
        Widget page(Widget bar) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            bar,
            if (calendar != null && PeriodBanners.speaks(calendar))
              PeriodBanners(week: calendar),
            EtStepSwitcher(
              stepKey: (mode, _monday),
              forward: _forward,
              child: PublishedWeek(
                view: view,
                mode: mode,
                week: week,
                linked: _linked,
                domain: _domain,
                onLink: _link,
                onDay: cubit.setDay,
                onOpen: (cell) => _open(cell, week.now?.current?.id),
              ),
            ),
            ClassTimetableDistribution(
              view: view,
              cells: view.published,
              linked: _linked,
              onLink: _link,
              hint: mode == ClassTimetableMode.week
                  ? expectsPhysicalKeyboard
                        ? l10n.agdTtHoverHint
                        : l10n.agdTtTapHint
                  : null,
              domainFilter: _domain,
              onDomainFilter: (d) => setState(() => _domain = d),
            ),
          ],
        );
        return PageActionShortcut(
          action: PageAction.print,
          onInvoke: widget.onPrint,
          child: narrow
              ? page(toolbar)
              : ResultsStickyFrame(
                  sticky: toolbar,
                  builder: (context, slot) => page(slot),
                ),
        );
      },
    );
  }
}
