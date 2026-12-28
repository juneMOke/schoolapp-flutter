part of 'class_dash_segments.dart';

/// La pastille blanche posée sous le choix retenu.
class _Pill extends StatelessWidget {
  final Color tone;
  final bool underlined;

  const _Pill({required this.tone, required this.underlined});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: AppRadius.brMd,
      boxShadow: AppElevation.shadowCard,
    ),
    child: ClipRRect(
      borderRadius: AppRadius.brMd,
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.modeSwitch),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          border: underlined
              ? Border(
                  bottom: BorderSide(
                    color: tone,
                    width: AppDimensions.clsDashSegmentLine,
                  ),
                )
              : null,
        ),
      ),
    ),
  );
}

class _SegmentTile<T> extends StatelessWidget {
  final ClassDashSegment<T> segment;
  final bool selected;
  final bool colored;
  final VoidCallback onTap;

  const _SegmentTile({
    required this.segment,
    required this.selected,
    required this.colored,
    required this.onTap,
  });

  void _tap(BuildContext context) {
    onTap();
    // Un choix à demi caché au bord du rail revient en vue ; la page, elle, ne
    // bouge pas.
    final rail = Scrollable.maybeOf(context, axis: Axis.horizontal);
    final tile = context.findRenderObject();
    if (rail == null || tile == null) return;
    rail.position.ensureVisible(
      tile,
      alignment: 0.5,
      duration: etDuration(context, AppMotion.modeSwitch),
      curve: AppMotion.glide,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.financeInk : AppColors.textMutedAa;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '${segment.fullLabel ?? segment.label}, ${segment.count}',
      excludeSemantics: true,
      onTap: () => _tap(context),
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: () => _tap(context),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (segment.icon case final icon?) ...[
              Icon(
                icon,
                size: AppDimensions.clsDashIcon,
                color: selected ? segment.tone : ink,
              ),
              const SizedBox(width: AppSpacing.tight),
            ],
            if (segment.dot case final dot?) ...[
              CircleAvatar(
                radius: AppDimensions.clsDashDot / 2,
                backgroundColor: dot,
              ),
              const SizedBox(width: AppSpacing.tight),
            ],
            Text(
              segment.label,
              maxLines: 1,
              softWrap: false,
              style: ClassDashSegments._style.copyWith(color: ink),
            ),
            const SizedBox(width: AppSpacing.sm),
            _badge(),
          ],
        ),
      ),
    );
  }

  Widget _badge() {
    final filled = selected && colored;
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.clsDashBadgeMin,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.clsDashBadgePad,
        vertical: AppDimensions.clsDashSplitGap,
      ),
      alignment: Alignment.center,
      height: AppDimensions.clsDashBadgeMin,
      decoration: BoxDecoration(
        color: filled
            ? segment.tone
            : colored
            ? AppColors.clsDashBadge
            : selected
            ? AppColors.clsDashRail
            : AppColors.surfaceRaised,
        borderRadius: AppRadius.brPill,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${segment.count}',
          style: ClassDashSegments._countStyle.copyWith(
            color: filled ? AppColors.textOnDark : AppColors.financeInk,
          ),
        ),
      ),
    );
  }
}
