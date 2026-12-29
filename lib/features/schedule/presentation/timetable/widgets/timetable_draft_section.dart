import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/timetable/class_timetable_view.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_class_palette.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/class_week_builder.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/draft_drop.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_marks.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/draft_gestures.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/timetable_course_reserve.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/widgets/toolbar/draft_toolbar.dart';
import 'package:school_app_flutter/features/schedule/presentation/widgets/schedule_week_grid.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le brouillon d'une classe : les outils, la réserve, puis la grille à
/// construire. On place en **touchant un créneau** à toutes les largeurs ; à
/// partir de 976 dp reçus, on glisse aussi et la réserve passe à côté de la
/// grille. C'est la semaine type : ni dates ni bandeaux, toujours en Semaine.
class TimetableDraftSection extends StatefulWidget {
  final ClassTimetableView view;
  final DraftGestures gestures;
  final bool online;
  final bool canUndo;

  /// Un geste est en cours : les actions attendent.
  final bool busy;
  final VoidCallback? onCopy;
  final VoidCallback onPublish;

  const TimetableDraftSection({
    super.key,
    required this.view,
    required this.gestures,
    required this.online,
    required this.canUndo,
    required this.busy,
    required this.onCopy,
    required this.onPublish,
  });

  @override
  State<TimetableDraftSection> createState() => _TimetableDraftSectionState();
}

class _TimetableDraftSectionState extends State<TimetableDraftSection> {
  final _dragged = ValueNotifier<TimetableDragData?>(null);

  @override
  void dispose() {
    _dragged.dispose();
    super.dispose();
  }

  /// À la souris (poste, web) le glisser part tout de suite ; au doigt, après
  /// un appui long.
  static bool get _pointerFirst =>
      kIsWeb ||
      const {
        TargetPlatform.linux,
        TargetPlatform.macOS,
        TargetPlatform.windows,
      }.contains(defaultTargetPlatform);

  ScheduleGridDrag _drag() {
    final view = widget.view;
    return ScheduleGridDrag(
      longPress: !_pointerFirst,
      active: _dragged,
      canDrop: (data, day, slot) =>
          DraftDrop.onSlot(view, data, day, slot) is! DropIgnored,
      blocked: (data, day, slot) =>
          DraftDrop.onSlot(view, data, day, slot) is DropRefused,
      onDrop: (data, day, slot) => unawaited(
        widget.gestures.apply(DraftDrop.onSlot(view, data, day, slot)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = widget.view;
    final gestures = widget.gestures;
    final busy = widget.busy;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= AppBreakpoints.sideBySideMin;
        // Sans les autres classes, aucun conflit ne se voit : on ne pose rien.
        final editable = view.othersKnown && !busy;
        final drag = wide && editable ? _drag() : null;
        final toolbar = DraftToolbar(
          help: wide ? l10n.agdTtHelpDrag : l10n.agdTtHelpTap,
          onUndo: widget.canUndo && editable
              ? () => unawaited(gestures.undo())
              : null,
          onAbandon: busy ? null : () => unawaited(gestures.abandon()),
          onCopy: widget.onCopy,
          onPublish: busy ? null : widget.onPublish,
        );
        final reserve = EtRiseIn(
          offset: const Offset(-AppDimensions.motionRiseBlock, 0),
          child: TimetableCourseReserve(
            view: view,
            side: wide,
            drag: drag,
            onDropped: (data) =>
                unawaited(gestures.apply(DraftDrop.onReserve(data))),
          ),
        );
        final grid = ScheduleWeekGrid(
          timetable: ClassWeekBuilder.build(view, view.draft),
          palette: ScheduleClassPalette.byCourse(
            ClassWeekBuilder.courseVisuals(view),
          ),
          today: null,
          keepSaturday: true,
          marks: ScheduleGridMarks(
            alerts: TimetableMarks.draftAlerts(view, l10n),
          ),
          drag: drag,
          onTapSlot: editable
              ? (day, slot) => unawaited(gestures.openSlot(day, slot))
              : null,
          look: ScheduleGridLook.classTimetable,
        );
        final body = wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.lg,
                children: [
                  SizedBox(
                    width: AppDimensions.timetableReserveWidth,
                    child: reserve,
                  ),
                  Expanded(child: grid),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [reserve, grid],
              );
        Widget page(Widget bar) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [bar, body],
        );
        return constraints.maxWidth < AppBreakpoints.dataTableCardsMax
            ? page(toolbar)
            : ResultsStickyFrame(
                sticky: toolbar,
                builder: (context, slot) => page(slot),
              );
      },
    );
  }
}
