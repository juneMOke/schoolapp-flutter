part of 'schedule_week_grid.dart';

/// Case de la grille d'un enseignant : vide (créneau libre) ou puce de séance
/// cliquable.
class _Cell extends StatelessWidget {
  final TimetableCell? cell;
  final Weekday day;
  final TimeSlot timeSlot;
  final bool isToday;
  final double minHeight;
  final ScheduleClassPalette palette;
  final AppLocalizations l10n;
  final void Function(TimetableCell cell)? onOpenCell;
  final ScheduleGridMarks marks;
  final bool firstRow;

  const _Cell({
    required this.cell,
    required this.day,
    required this.timeSlot,
    required this.isToday,
    required this.minHeight,
    required this.palette,
    required this.l10n,
    required this.onOpenCell,
    this.marks = ScheduleGridMarks.none,
    this.firstRow = false,
  });

  @override
  Widget build(BuildContext context) {
    final current = cell;
    return Container(
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: isToday ? AppColors.stateHover : null,
        border: const Border(left: BorderSide(color: AppColors.border)),
      ),
      child: _content(current),
    );
  }

  Widget? _content(TimetableCell? current) {
    final open = onOpenCell;
    final place =
        '${ScheduleWeekdayLabels.long(l10n, day)} · '
        '${ScheduleTimeFormat.hourMinute(timeSlot.startTime)} – '
        '${ScheduleTimeFormat.hourMinute(timeSlot.endTime)}';
    // Libellé lecteur d'écran : le jour n'est porté que par la colonne
    // (invisible au balayage), on le compose donc explicitement.
    final spoken = current == null
        ? place
        : '$place · ${current.subjectLabel} · ${current.classroomLabel}';
    if (marks.closedDays[day] case final closed?) {
      return SuspendedSlot(
        closed: closed,
        first: firstRow,
        course: current?.subjectLabel,
        place: spoken,
        onTap: current == null || open == null ? null : () => open(current),
      );
    }
    if (current == null) return null;
    return ScheduleSessionChip(
      cell: current,
      visual: palette.visualForCell(current),
      semanticsLabel: spoken,
      suspended: marks.suspended[current.sessionId],
      now: current.sessionId == marks.currentSessionId
          ? l10n.classTimetableNow
          : null,
      onTap: open == null ? null : () => open(current),
    );
  }
}
