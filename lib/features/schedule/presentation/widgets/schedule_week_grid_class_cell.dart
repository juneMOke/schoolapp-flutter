part of 'schedule_week_grid.dart';

/// Une case de la grille d'une classe : la séance, le créneau hachuré d'un
/// jour sans cours, le créneau libre (hachuré en consultation, « + » en
/// brouillon) et, aujourd'hui, la ligne « maintenant ».
class _ClassCell extends StatelessWidget {
  final TimetableCell? cell;
  final Weekday day;
  final TimeSlot timeSlot;
  final bool isToday;
  final bool firstRow;
  final double width;
  final ScheduleClassPalette palette;
  final AppLocalizations l10n;
  final void Function(TimetableCell cell)? onOpenCell;
  final void Function(Weekday day, TimeSlot slot)? onTapSlot;
  final ScheduleGridMarks marks;
  final ScheduleGridDrag? drag;

  const _ClassCell({
    required this.cell,
    required this.day,
    required this.timeSlot,
    required this.isToday,
    required this.firstRow,
    required this.width,
    required this.palette,
    required this.l10n,
    required this.onOpenCell,
    required this.onTapSlot,
    required this.marks,
    required this.drag,
  });

  String get _place =>
      '${ScheduleWeekdayLabels.long(l10n, day)} · '
      '${ScheduleTimeFormat.hourMinute(timeSlot.startTime)} – '
      '${ScheduleTimeFormat.hourMinute(timeSlot.endTime)}';

  String _spoken(TimetableCell cell) =>
      '$_place · ${cell.subjectLabel} · ${cell.teacherLabel}';

  @override
  Widget build(BuildContext context) {
    final tapSlot = onTapSlot;
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.timetableGridRowMinHeight,
      ),
      decoration: BoxDecoration(
        color: isToday
            ? AppColors.orDoux.withValues(
                alpha: AppDimensions.timetableTodayCellVeil,
              )
            : null,
        border: const Border(left: BorderSide(color: AppColors.border)),
      ),
      child: _NowLine(
        visible: isToday,
        slot: timeSlot,
        clockMinute: marks.clockMinute,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: tapSlot == null ? _readOnly() : _editable(context, tapSlot),
        ),
      ),
    );
  }

  Widget _readOnly() {
    final current = cell;
    final open = onOpenCell;
    if (marks.closedDays[day] case final closed?) {
      return SuspendedSlot(
        closed: closed,
        first: firstRow,
        course: current?.subjectLabel,
        place: current == null ? _place : _spoken(current),
        onTap: current == null || open == null ? null : () => open(current),
      );
    }
    if (current == null) return const _EmptySlot();
    return _chip(current, onTap: open == null ? null : () => open(current));
  }

  Widget _chip(TimetableCell current, {VoidCallback? onTap}) {
    final hover = marks.onHoverCours;
    return ClassSessionChip(
      cell: current,
      tone: palette.visualForCell(current).accent,
      semanticsLabel: _spoken(current),
      onTap: onTap,
      emphasis: marks.emphasisOf(current),
      alert: marks.alerts[current.sessionId],
      now: current.sessionId == marks.currentSessionId
          ? l10n.classTimetableNow
          : null,
      onHover: hover == null
          ? null
          : (inside) => hover(inside ? current.coursId : null),
    );
  }

  /// En brouillon, la case entière est une cible ; à partir de 976 dp, la
  /// séance se glisse et la case en reçoit une. Pendant qu'on glisse, les
  /// créneaux où l'enseignant est déjà pris se rayent de rouge.
  Widget _editable(
    BuildContext context,
    void Function(Weekday day, TimeSlot slot) tapSlot,
  ) {
    final current = cell;
    final drag = this.drag;
    Widget target({
      bool dropping = false,
      bool blocked = false,
    }) => EteeloActivatable(
      onActivate: () => tapSlot(day, timeSlot),
      semanticLabel: current == null
          ? _place
          : '${_spoken(current)}'
                '${marks.alerts[current.sessionId] == null ? '' : ' · ${marks.alerts[current.sessionId]}'}',
      builder: (context, highlight) => current == null || dropping
          ? _FreeSlot(
              lit: highlight.any || dropping,
              dropping: dropping,
              blocked: blocked,
              label: l10n.classTimetableDrop,
            )
          : _BlockedVeil(
              visible: blocked,
              child: IgnorePointer(child: _chip(current)),
            ),
    );
    if (drag == null) return target();
    final receiver = DragTarget<TimetableDragData>(
      onWillAcceptWithDetails: (d) => drag.canDrop(d.data, day, timeSlot),
      onAcceptWithDetails: (d) => drag.onDrop(d.data, day, timeSlot),
      builder: (context, candidates, _) =>
          ValueListenableBuilder<TimetableDragData?>(
            valueListenable: drag.active,
            builder: (context, active, _) {
              final blocked =
                  active != null && drag.blocked(active, day, timeSlot);
              return target(
                dropping: candidates.isNotEmpty && !blocked,
                blocked: blocked,
              );
            },
          ),
    );
    if (current == null) return receiver;
    return TimetableDraggable(
      drag: drag,
      data: SessionDragData(current, day, timeSlot),
      feedback: SizedBox(
        width: width,
        height: AppDimensions.timetableGridRowMinHeight,
        child: _chip(current),
      ),
      child: receiver,
    );
  }
}

/// Le créneau libre d'une consultation : hachures très pâles.
class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) => const ClipRRect(
    borderRadius: AppRadius.brMd,
    child: CustomPaint(
      painter: HatchPainter(
        color: AppColors.timetableEmptyHatch,
        gap: AppDimensions.timetableEmptyHatchGap,
        stroke: AppDimensions.timetableEmptyHatchStroke,
      ),
      child: SizedBox.expand(),
    ),
  );
}
