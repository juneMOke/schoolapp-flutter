part of 'schedule_week_grid.dart';

/// En-tête de la grille : gouttière vide + un en-tête par jour (libellé long,
/// jour courant teinté et marqué « auj. »).
class _GridHeader extends StatelessWidget {
  final List<Weekday> days;
  final double columnWidth;
  final double gutter;
  final Weekday? today;
  final Map<Weekday, DateTime>? dates;
  final Map<Weekday, ScheduleClosedDay> closedDays;
  final AppLocalizations l10n;

  const _GridHeader({
    required this.days,
    required this.columnWidth,
    required this.gutter,
    required this.today,
    required this.dates,
    required this.closedDays,
    required this.l10n,
  });

  /// « 10 juin · auj. », « 8 juin · férié ».
  String _caption(BuildContext context, Weekday day) => [
    if (dates?[day] case final date?) TimetableDates.day(context, date),
    if (day == today) l10n.scheduleToday,
    ?closedDays[day]?.short,
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          SizedBox(width: gutter),
          for (final day in days)
            SizedBox(
              width: columnWidth,
              child: Semantics(
                header: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: day == today ? AppColors.stateHover : null,
                    border: const Border(
                      left: BorderSide(color: AppColors.border),
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        ScheduleWeekdayLabels.long(l10n, day),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelMedium.copyWith(
                          color: day == today
                              ? AppColors.bleuArdoise
                              : AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_caption(context, day) case final caption
                          when caption.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          caption,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelSmall.copyWith(
                            color: day == today
                                ? AppColors.bleuArdoise
                                : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Une ligne de créneau : gouttière heures + une case par jour visible.
class _SlotRow extends StatelessWidget {
  final TimetableRow row;
  final List<Weekday> days;
  final double columnWidth;
  final double gutter;
  final double minHeight;
  final Weekday? today;
  final ScheduleClassPalette palette;
  final AppLocalizations l10n;
  final void Function(TimetableCell cell)? onOpenCell;
  final void Function(Weekday day, TimeSlot slot)? onTapSlot;
  final ScheduleGridMarks marks;
  final ScheduleGridDrag? drag;
  final bool firstRow;

  /// Habillage classe : le défilement de côté, qui fige la gouttière des
  /// heures ; `null` : habillage historique.
  final ScrollController? frozen;

  /// Habillage classe : une ligne sur deux est teintée.
  final bool zebra;

  const _SlotRow({
    required this.row,
    required this.days,
    required this.columnWidth,
    required this.gutter,
    required this.minHeight,
    required this.today,
    required this.palette,
    required this.l10n,
    required this.onOpenCell,
    required this.onTapSlot,
    required this.marks,
    required this.drag,
    required this.firstRow,
    this.frozen,
    this.zebra = false,
  });

  @override
  Widget build(BuildContext context) {
    final frozen = this.frozen;
    final start = ScheduleTimeFormat.hourMinute(row.timeSlot.startTime);
    final end = ScheduleTimeFormat.hourMinute(row.timeSlot.endTime);
    final background = frozen == null
        ? null
        : zebra
        ? ColorMix.mix(
            AppColors.surfaceRaised,
            AppColors.terreCuite,
            AppDimensions.timetableZebraShare,
          )
        : AppColors.surfaceRaised;
    final content = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: gutter,
            child: frozen == null ? _TimeGutter(start: start, end: end) : null,
          ),
          for (final day in days)
            SizedBox(
              width: columnWidth,
              child: frozen == null
                  ? _Cell(
                      cell: row.cellFor(day),
                      day: day,
                      timeSlot: row.timeSlot,
                      isToday: day == today,
                      minHeight: minHeight,
                      palette: palette,
                      l10n: l10n,
                      onOpenCell: onOpenCell,
                      marks: marks,
                      firstRow: firstRow,
                    )
                  : _ClassCell(
                      cell: row.cellFor(day),
                      day: day,
                      timeSlot: row.timeSlot,
                      isToday: day == today,
                      firstRow: firstRow,
                      width: columnWidth,
                      palette: palette,
                      l10n: l10n,
                      onOpenCell: onOpenCell,
                      onTapSlot: onTapSlot,
                      marks: marks,
                      drag: drag,
                    ),
            ),
        ],
      ),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: const Border(top: BorderSide(color: AppColors.border)),
      ),
      // IntrinsicHeight borne la hauteur de la ligne (sinon `stretch` force une
      // hauteur infinie dans un parent scrollable verticalement).
      child: frozen == null
          ? content
          : Stack(
              children: [
                content,
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: gutter,
                  child: _Frozen(
                    controller: frozen,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: background,
                        border: const Border(
                          right: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: _ClassGutter(
                        start: start,
                        end: end,
                        now: _covers(row.timeSlot, marks.clockMinute),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Gouttière des heures (début / fin en mono, fin atténuée).
class _TimeGutter extends StatelessWidget {
  final String start;
  final String end;

  const _TimeGutter({required this.start, required this.end});

  @override
  Widget build(BuildContext context) {
    final mono = AppTextStyles.codeMuted;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(start, style: mono.copyWith(color: AppColors.textMuted)),
          Text(
            end,
            style: mono.copyWith(
              color: AppColors.textMuted.withValues(alpha: 0.55),
            ),
          ),
        ],
      ),
    );
  }
}

/// Le défilement de côté d'une semaine trop large, son ascenseur visible.
class _SideScroll extends StatefulWidget {
  final Widget child;

  const _SideScroll({required this.child});

  @override
  State<_SideScroll> createState() => _SideScrollState();
}

class _SideScrollState extends State<_SideScroll> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: widget.child,
    ),
  );
}
