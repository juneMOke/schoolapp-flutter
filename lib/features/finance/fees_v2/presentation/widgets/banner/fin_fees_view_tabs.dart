import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Par classe » / « Grille de l'école » : chaque onglet a la largeur de son
/// libellé, et le curseur clair glisse de l'un à l'autre en changeant de
/// largeur (M1, 380 ms) — les onglets partagés du bandeau, eux, sont égaux.
class FinFeesViewTabs extends StatelessWidget {
  final FinFeesView selected;
  final ValueChanged<FinFeesView> onSelected;

  const FinFeesViewTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const _height =
      AppDimensions.finFeesTabHeight + 2 * AppDimensions.finFeesTabInset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tabs = [
      (FinFeesView.byClass, l10n.finFeesViewByClass, Icons.school_outlined),
      (FinFeesView.grid, l10n.finFeesViewGrid, Icons.grid_view_outlined),
    ];
    final style = DefaultTextStyle.of(context).style.merge(
      AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w600),
    );
    final scaler = MediaQuery.textScalerOf(context);
    double natural(String label) {
      final p = TextPainter(
        text: TextSpan(text: label, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
      )..layout();
      final w = p.width.ceilToDouble();
      p.dispose();
      return w +
          AppDimensions.finFeesEditIcon +
          AppSpacing.sm +
          2 * AppDimensions.finFeesTabPadH;
    }

    return Semantics(
      container: true,
      label: l10n.finFeesViewsA11y,
      explicitChildNodes: true,
      child: LayoutBuilder(
        builder: (context, c) {
          const chrome =
              2 * AppDimensions.finFeesTabInset + AppDimensions.finFeesTabGap;
          final wanted = [for (final t in tabs) natural(t.$2)];
          final sum = wanted.fold(0.0, (a, b) => a + b);
          // Trop étroit : chacun cède sa part, le libellé rétrécit dedans.
          final ratio = math.min(1.0, (c.maxWidth - chrome) / sum);
          final widths = [for (final w in wanted) w * ratio];
          final i = selected == FinFeesView.byClass ? 0 : 1;
          return Container(
            width: widths[0] + widths[1] + chrome,
            height: _height,
            decoration: BoxDecoration(
              color: AppColors.enrollmentBannerTabTray,
              border: Border.all(color: AppColors.calendarBannerTileBorder),
              borderRadius: AppRadius.brLg,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedPositionedDirectional(
                  duration: etDuration(context, AppMotion.tabCursor),
                  curve: AppMotion.glide,
                  start:
                      AppDimensions.finFeesTabInset -
                      AppDimensions.finFeesPanelRule +
                      (i == 0 ? 0 : widths[0] + AppDimensions.finFeesTabGap),
                  top:
                      AppDimensions.finFeesTabInset -
                      AppDimensions.finFeesPanelRule,
                  width: widths[i],
                  height: AppDimensions.finFeesTabHeight,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.blancCasse,
                      borderRadius: AppRadius.brMd,
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final (k, (view, label, icon)) in tabs.indexed)
                      Expanded(
                        flex: (widths[k] * 10).round(),
                        child: _Tab(
                          label: label,
                          icon: icon,
                          selected: k == i,
                          style: style,
                          onTap: () => onSelected(view),
                        ),
                      ),
                  ],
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
  final bool selected;
  final TextStyle style;
  final VoidCallback onTap;

  const _Tab({
    required this.label,
    required this.icon,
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
      child: SizedBox(
        height: FinFeesViewTabs._height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
