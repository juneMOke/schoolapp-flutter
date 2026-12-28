part of 'schedule_week_grid.dart';

/// Le créneau libre d'un brouillon : tirets neutres et « + », allumés en terre
/// cuite au survol ou au dépôt (« Déposer »), rayés de rouge quand
/// l'enseignant du cours glissé est déjà pris.
class _FreeSlot extends StatelessWidget {
  final bool lit;
  final bool dropping;
  final bool blocked;
  final String label;

  const _FreeSlot({
    required this.lit,
    required this.dropping,
    required this.blocked,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final ink = lit ? AppColors.terreCuite : AppColors.textMuted;
    return _BlockedVeil(
      visible: blocked,
      child: EteeloDashedContainer(
        backgroundColor: lit
            ? AppColors.timetableWarmSurfaceDeep
            : AppColors.surfaceRaised,
        borderColor: lit ? AppColors.terreCuite : AppColors.border,
        borderRadius: AppRadius.brMd,
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, size: AppSpacing.md, color: ink),
              if (dropping) ...[
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(color: ink),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Les rayures rouges d'un créneau où l'enseignant est déjà pris.
class _BlockedVeil extends StatelessWidget {
  final bool visible;
  final Widget child;

  const _BlockedVeil({required this.visible, required this.child});

  @override
  Widget build(BuildContext context) => !visible
      ? child
      : Stack(
          fit: StackFit.passthrough,
          children: [
            Opacity(
              opacity: AppDimensions.timetableDragGhostOpacity,
              child: child,
            ),
            Positioned.fill(
              child: ClipRRect(
                borderRadius: AppRadius.brMd,
                child: CustomPaint(
                  painter: HatchPainter(
                    color: AppColors.error.withValues(
                      alpha: AppDimensions.timetableHeaderTodayVeil,
                    ),
                    gap: AppDimensions.agdTtSuspendedHatchGap,
                    stroke: AppDimensions.agdTtSuspendedHatchStroke,
                  ),
                ),
              ),
            ),
          ],
        );
}

/// La ligne « maintenant », à l'heure de l'école, dans la colonne
/// d'aujourd'hui.
class _NowLine extends StatelessWidget {
  final bool visible;
  final TimeSlot slot;
  final int? clockMinute;
  final Widget child;

  const _NowLine({
    required this.visible,
    required this.slot,
    required this.clockMinute,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final minute = clockMinute;
    if (!visible || minute == null || !_covers(slot, minute)) return child;
    final range = MinuteRange.fromClocks(slot.startTime, slot.endTime)!;
    final share =
        (minute - range.startMinute) / (range.endMinute - range.startMinute);
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: Alignment(0, share * 2 - 1),
              child: Row(
                children: [
                  Container(
                    width: AppDimensions.timetableNowDot,
                    height: AppDimensions.timetableNowDot,
                    decoration: const BoxDecoration(
                      color: AppColors.terreCuite,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const Expanded(
                    child: ColoredBox(
                      color: AppColors.terreCuite,
                      child: SizedBox(height: AppDimensions.agdTtNowLine),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Le créneau couvre-t-il cette minute du jour ?
bool _covers(TimeSlot slot, int? minute) {
  final range = MinuteRange.fromClocks(slot.startTime, slot.endTime);
  return range != null &&
      minute != null &&
      range.startMinute <= minute &&
      minute < range.endMinute;
}
