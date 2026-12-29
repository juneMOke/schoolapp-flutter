part of 'agenda_segmented.dart';

class _Segment<T> extends StatelessWidget {
  final AgendaSegment<T> segment;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _Segment({
    required this.segment,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.textPrimary : AppColors.textSecondary;
    final radius = BorderRadius.circular(AppDimensions.agendaSegmentRadius);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
            minWidth: AppDimensions.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.tight,
                children: [
                  if (segment.icon case final icon?)
                    Icon(
                      icon,
                      size: AppDimensions.agendaSegmentIcon,
                      color: selected ? accent : ink,
                    ),
                  Text(
                    segment.label,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: ink,
                    ),
                  ),
                  if (segment.count case final count?)
                    _Count(count, selected: selected, accent: accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La carte blanche du choix actif, soulignée de [accent].
class _Pill extends StatelessWidget {
  final Color accent;
  final double height;

  const _Pill({required this.accent, required this.height});

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: BorderRadius.circular(AppDimensions.agendaSegmentRadius),
      boxShadow: [
        BoxShadow(color: accent, offset: const Offset(0, 1.5)),
        ...AppElevation.shadowRaised,
      ],
    ),
  );
}

class _Count extends StatelessWidget {
  static final style = AppTypography.labelSmall.copyWith(
    fontWeight: FontWeight.w700,
  );

  final int count;
  final bool selected;
  final Color accent;

  const _Count(this.count, {required this.selected, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.agendaSegmentCount,
      minHeight: AppDimensions.agendaSegmentCount,
    ),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    decoration: BoxDecoration(
      color: selected ? accent : AppColors.agendaSegmentCount,
      borderRadius: AppRadius.brPill,
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        '$count',
        style: style.copyWith(
          color: selected ? AppColors.textOnDark : AppColors.textSecondary,
        ),
      ),
    ),
  );
}
