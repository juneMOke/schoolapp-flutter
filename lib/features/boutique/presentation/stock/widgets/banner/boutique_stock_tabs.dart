import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois onglets sur leur plateau sombre : chacun prend la largeur de son
/// libellé, le curseur clair glisse de l'un à l'autre.
class BoutiqueStockTabs extends StatelessWidget {
  final BoutiqueStockTab selected;

  /// « Articles », « Prix » en disposition étroite.
  final bool short;
  final int? movements;
  final ValueChanged<BoutiqueStockTab> onSelected;

  const BoutiqueStockTabs({
    super.key,
    required this.selected,
    required this.short,
    required this.movements,
    required this.onSelected,
  });

  static const _height =
      AppDimensions.finFeesTabHeight + 2 * AppDimensions.finFeesTabInset;
  static const _inner =
      AppDimensions.finFeesTabInset - AppDimensions.finFeesPanelRule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = [
      (
        BoutiqueStockTab.articles,
        short
            ? l10n.boutiqueStockTabArticlesShort
            : l10n.boutiqueStockTabArticles,
        Icons.layers_outlined,
        null,
      ),
      (
        BoutiqueStockTab.prices,
        short ? l10n.boutiqueStockTabPricesShort : l10n.boutiqueStockTabPrices,
        Icons.sell_outlined,
        null,
      ),
      (
        BoutiqueStockTab.movements,
        l10n.boutiqueStockTabMovements,
        Icons.history_rounded,
        movements,
      ),
    ];
    final style = DefaultTextStyle.of(context).style.merge(
      AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
    );
    final scaler = MediaQuery.textScalerOf(context);
    double natural(String label, int? count) {
      final p = TextPainter(
        text: TextSpan(
          text: count == null ? label : '$label $count',
          style: style,
        ),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final w = p.width.ceilToDouble();
      p.dispose();
      return w +
          AppDimensions.finFeesEditIcon +
          AppSpacing.sm +
          (count == null ? 0 : AppSpacing.xl) +
          2 * AppDimensions.finFeesTabPadH;
    }

    return Semantics(
      container: true,
      label: l10n.boutiqueStockTabsA11y,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, c) {
          const gap = AppDimensions.finFeesTabGap;
          const chrome = 2 * AppDimensions.finFeesTabInset;
          final wanted = [for (final t in tabs) natural(t.$2, t.$4)];
          final sum = wanted.fold(0.0, (a, b) => a + b);
          final free = c.maxWidth - chrome - 2 * gap;
          // Trop étroit : chacun cède sa part, le libellé rétrécit dedans.
          final ratio = math.min(1.0, free / sum);
          final widths = [for (final w in wanted) w * ratio];
          final starts = [
            _inner,
            _inner + widths[0] + gap,
            _inner + widths[0] + widths[1] + 2 * gap,
          ];
          final i = selected.index;
          return Container(
            width: widths.fold(chrome + 2 * gap, (a, b) => a! + b),
            height: _height,
            decoration: BoxDecoration(
              color: AppColors.enrollmentBannerTabTray,
              border: Border.all(color: AppColors.calendarBannerTileBorder),
              borderRadius: AppRadius.brLg,
            ),
            child: Stack(
              children: [
                AnimatedPositionedDirectional(
                  duration: etDuration(context, AppMotion.tabCursor),
                  curve: AppMotion.glide,
                  start: starts[i],
                  top: _inner,
                  width: widths[i],
                  height: AppDimensions.finFeesTabHeight,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.blancCasse,
                      borderRadius: AppRadius.brMd,
                    ),
                  ),
                ),
                for (final (k, (tab, label, icon, count)) in tabs.indexed)
                  PositionedDirectional(
                    start: starts[k],
                    top: 0,
                    bottom: 0,
                    width: widths[k],
                    child: _Tab(
                      label: label,
                      icon: icon,
                      count: count,
                      selected: k == i,
                      style: style,
                      onTap: () => onSelected(tab),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Un onglet, cible sur toute la hauteur du plateau.
class _Tab extends StatelessWidget {
  final String label;
  final IconData icon;
  final int? count;
  final bool selected;
  final TextStyle style;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
    required this.count,
    required this.selected,
    required this.style,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    inMutuallyExclusiveGroup: true,
    child: InkWell(
      borderRadius: AppRadius.brLg,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            children: [
              Icon(
                icon,
                size: AppDimensions.finFeesEditIcon,
                color: selected ? AppColors.terreCuite : AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedDefaultTextStyle(
                duration: etDuration(context, AppMotion.fast),
                style: style.copyWith(
                  color: selected
                      ? AppColors.financeInk
                      : AppColors.kubaBannerOn,
                ),
                child: Text(label, maxLines: 1, softWrap: false),
              ),
              if (count case final n?) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppDimensions.finFeesPillPadV,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.enrollmentBannerTabBadgeSelected
                        : AppColors.kubaBannerTileHover,
                    borderRadius: AppRadius.brPill,
                  ),
                  child: Text(
                    '$n',
                    style: AppTypography.labelSmall.copyWith(
                      color: selected
                          ? AppColors.financeInk
                          : AppColors.kubaBannerOn,
                      fontWeight: FontWeight.w700,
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
