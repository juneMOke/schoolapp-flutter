part of 'filter_list_nav.dart';

class _NavRow<T, S> extends StatelessWidget {
  final FilterListNavItem<T, S> item;
  final bool active;
  final VoidCallback onTap;

  const _NavRow({
    required this.item,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final motion = resultsMotion(context);
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.filterNavRowRadius),
          onTap: onTap,
          child: AnimatedContainer(
            duration: motion ? AppMotion.fast : Duration.zero,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.filterNavRowMin,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingS,
              vertical: AppDimensions.spacingXS,
            ),
            decoration: BoxDecoration(
              color: active ? item.toneSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(
                AppDimensions.filterNavRowRadius,
              ),
              border: Border(
                left: BorderSide(
                  color: active ? item.tone : Colors.transparent,
                  width: AppDimensions.filterNavAccent,
                ),
              ),
            ),
            child: Row(
              children: [
                _Pastille(icon: item.icon, tone: item.tone, filled: active),
                const SizedBox(width: AppDimensions.spacingS),
                Expanded(
                  child: Text(
                    item.label,
                    style: active
                        ? AppTypography.titleSmall
                        : AppTypography.bodyMedium,
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                _Count(count: item.count, tone: item.tone, active: active),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SubRow<S> extends StatelessWidget {
  final FilterListNavSub<S> sub;
  final Color tone;
  final bool active;
  final VoidCallback onTap;

  const _SubRow({
    required this.sub,
    required this.tone,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.filterNavRowRadius),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.filterNavRowMin,
          ),
          child: Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.filterNavSubIndent,
              right: AppDimensions.spacingS,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    sub.label,
                    style:
                        (active
                                ? AppTypography.titleSmall
                                : AppTypography.bodySmall)
                            .copyWith(color: active ? tone : null),
                  ),
                ),
                Text(
                  '${sub.count}',
                  style: AppTextStyles.caption.copyWith(
                    color: tone,
                    fontFeatures: AppTextStyles.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pastille extends StatelessWidget {
  final IconData icon;
  final Color tone;
  final bool filled;

  const _Pastille({
    required this.icon,
    required this.tone,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimensions.filterNavIcon,
      height: AppDimensions.filterNavIcon,
      decoration: BoxDecoration(
        color: filled
            ? tone
            : tone.withValues(alpha: AppDimensions.filterNavPastilleAlpha),
        borderRadius: BorderRadius.circular(AppDimensions.filterNavRowRadius),
      ),
      child: Icon(
        icon,
        size: AppDimensions.filterNavGlyph,
        color: filled ? AppColors.textOnDark : tone,
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int? count;
  final Color tone;
  final bool active;

  const _Count({required this.count, required this.tone, required this.active});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.badge.copyWith(
      color: tone,
      fontFeatures: AppTextStyles.tabularFigures,
    );
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.filterNavCountMin,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.filterNavCountPadV,
      ),
      decoration: BoxDecoration(
        color: active
            ? AppColors.surfaceRaised
            : tone.withValues(alpha: AppDimensions.filterNavCountAlpha),
        borderRadius: BorderRadius.circular(AppDimensions.filterNavRowRadius),
      ),
      alignment: Alignment.center,
      child: ResultsCount(
        value: count?.toDouble(),
        format: (v) => '${v.round()}',
        style: style,
        empty: '…',
      ),
    );
  }
}
