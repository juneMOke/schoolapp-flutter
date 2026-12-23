import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Un onglet du bandeau.
class KubaBannerTab<T> {
  final T value;
  final String label;
  final IconData? icon;

  /// Le compteur à droite du libellé (« Élèves 468 »).
  final int? count;

  const KubaBannerTab({
    required this.value,
    required this.label,
    this.icon,
    this.count,
  });
}

/// Les onglets segmentés du bandeau sombre : un curseur clair qui **glisse**
/// d'un onglet à l'autre (spec §4.5 A). Le `SegmentedTabFilter` du socle fait
/// apparaître l'onglet choisi en fondu ; son défaut ne change pas ici.
///
/// Les onglets ont tous la largeur du plus large : le curseur garde sa taille
/// en glissant. [expand] : la barre prend toute la largeur (étroit).
class KubaBannerTabs<T> extends StatelessWidget {
  final List<KubaBannerTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool expand;
  final String semanticsLabel;

  const KubaBannerTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.semanticsLabel,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final index = tabs
        .indexWhere((t) => t.value == selected)
        .clamp(0, tabs.length - 1);
    final still = MediaQuery.disableAnimationsOf(context);
    final n = tabs.length;

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        for (var i = 0; i < n; i++)
          Expanded(child: _tab(context, tabs[i], selected: i == index)),
      ],
    );

    final tray = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.enrollmentBannerTabTray,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
        borderRadius: AppRadius.brLg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedAlign(
                // Le curseur clair glisse sous l'onglet choisi (M2).
                duration: still ? Duration.zero : AppMotion.tabCursor,
                curve: AppMotion.glide,
                alignment: Alignment(n == 1 ? 0 : -1 + 2 * index / (n - 1), 0),
                child: FractionallySizedBox(
                  widthFactor: 1 / n,
                  heightFactor: 1,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.blancCasse,
                      borderRadius: AppRadius.brMd,
                      boxShadow: AppElevation.shadowKpi,
                    ),
                  ),
                ),
              ),
            ),
            // Sans largeur imposée, chaque onglet prend celle du plus large.
            if (expand) row else IntrinsicWidth(child: row),
          ],
        ),
      ),
    );

    return Semantics(
      container: true,
      label: semanticsLabel,
      explicitChildNodes: true,
      child: tray,
    );
  }

  Widget _tab(
    BuildContext context,
    KubaBannerTab<T> tab, {
    required bool selected,
  }) {
    final color = selected ? AppColors.bleuProfond : AppColors.kubaBannerOn;
    // `AnimatedDefaultTextStyle` REMPLACE le style hérité : sans la fusion,
    // l'onglet perdait la police du thème.
    final style = DefaultTextStyle.of(context).style.merge(
      AppTextStyles.body.copyWith(
        color: color,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
    final count = tab.count;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: count == null ? tab.label : '${tab.label}, ${formatCount(count)}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: AppRadius.brMd,
        onTap: () => onSelected(tab.value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expand ? AppSpacing.sm : AppSpacing.lg,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (tab.icon != null) ...[
                  Icon(
                    tab.icon,
                    size: AppDimensions.financeRowIconSize,
                    color: selected ? AppColors.terreCuite : color,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  // Trois onglets sur un téléphone : le libellé rétrécit
                  // plutôt que d'être coupé.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedDefaultTextStyle(
                      duration: AppMotion.fast,
                      style: style,
                      child: Text(tab.label, maxLines: 1, softWrap: false),
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: AppSpacing.sm),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.enrollmentBannerTabBadgeSelected
                          : AppColors.kubaBannerTile,
                      borderRadius: AppRadius.brPill,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs / 2,
                      ),
                      child: Text(
                        formatCount(count),
                        style: AppTextStyles.caption.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
