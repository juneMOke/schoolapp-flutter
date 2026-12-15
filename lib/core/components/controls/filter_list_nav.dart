import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Une sous-ligne d'une liste active (un motif et son nombre).
class FilterListNavSub<S> {
  final S value;
  final String label;
  final int count;

  const FilterListNavSub({
    required this.value,
    required this.label,
    required this.count,
  });
}

/// Une ligne de [FilterListNav] : pastille d'icône teintée, libellé,
/// compteur ; ses sous-lignes se déroulent quand elle est active.
class FilterListNavItem<T, S> {
  final T value;
  final IconData icon;
  final Color tone;
  final Color toneSoft;
  final String label;
  final int? count;
  final List<FilterListNavSub<S>> subs;

  const FilterListNavItem({
    required this.value,
    required this.icon,
    required this.tone,
    required this.toneSoft,
    required this.label,
    required this.count,
    this.subs = const [],
  });
}

/// Une liste verticale de filtres avec compteurs (Première inscription v2,
/// bloc C) : la ligne active a un fond teinté, un liseré et une pastille
/// pleine. Un compteur `null` est en attente (chargement).
class FilterListNav<T, S> extends StatelessWidget {
  final String title;
  final List<FilterListNavItem<T, S>> items;
  final T selected;
  final S? selectedSub;
  final ValueChanged<T> onSelected;

  /// Choisir un motif ; le rechoisir le retire (`null`).
  final ValueChanged<S?> onSubSelected;
  final String? footer;

  const FilterListNav({
    super.key,
    required this.title,
    required this.items,
    required this.selected,
    required this.onSelected,
    required this.onSubSelected,
    this.selectedSub,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppDimensions.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: AppDimensions.spacingS,
              bottom: AppDimensions.spacingS,
            ),
            child: Text(
              title.toUpperCase(),
              style: AppTextStyles.tableHeader.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          for (final item in items) ...[
            _NavRow<T, S>(
              item: item,
              active: item.value == selected,
              onTap: () => onSelected(item.value),
            ),
            if (item.value == selected && item.subs.isNotEmpty)
              for (final sub in item.subs)
                _SubRow<S>(
                  sub: sub,
                  tone: item.tone,
                  active: sub.value == selectedSub,
                  onTap: () => onSubSelected(
                    sub.value == selectedSub ? null : sub.value,
                  ),
                ),
          ],
          if (footer != null) ...[
            const Divider(height: AppDimensions.spacingL),
            Text(footer!, style: AppTextStyles.caption),
          ],
        ],
      ),
    );
  }
}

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
                        ? AppTextStyles.bodyStrong
                        : AppTextStyles.body,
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
                                ? AppTextStyles.bodyStrong
                                : AppTextStyles.caption)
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
