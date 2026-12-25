import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

class ExpenseSlidingTab<T> {
  final T value;
  final String label;
  final IconData? icon;
  final int? count;

  /// Une pastille de couleur devant le libellé.
  final Color? dot;

  const ExpenseSlidingTab({
    required this.value,
    required this.label,
    this.icon,
    this.count,
    this.dot,
  });
}

/// Des onglets de même largeur ; le fond blanc glisse sous l'onglet choisi
/// (M2, M3). [dark] : posés sur le bandeau bleu.
class ExpenseSlidingTabs<T> extends StatelessWidget {
  final List<ExpenseSlidingTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool dark;

  const ExpenseSlidingTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        _bar(context, box.maxWidth < AppBreakpoints.detailCompactMax),
  );

  /// Ce que pèse un onglet serré, en caractères : son libellé, ses signes.
  static int _weight(ExpenseSlidingTab<Object?> tab) =>
      tab.label.length +
      4 +
      (tab.icon == null ? 0 : 4) +
      (tab.dot == null ? 0 : 2) +
      (tab.count == null ? 0 : 5);

  Widget _bar(BuildContext context, bool tight) {
    final index = tabs.indexWhere((t) => t.value == selected);
    // Serrés, des parts égales réduiraient le plus long libellé seul.
    final weights = [for (final tab in tabs) tight ? _weight(tab) : 1];
    final total = weights.fold(0, (a, b) => a + b);
    final share = index < 0 ? 0.0 : weights[index] / total;
    final before = index < 0
        ? 0.0
        : weights.take(index).fold(0, (a, b) => a + b) / total;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: dark ? AppColors.enrollmentBannerTabTray : AppColors.depDayTrack,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: dark ? AppColors.calendarBannerTileBorder : AppColors.border,
        ),
      ),
      child: IntrinsicWidth(
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedFractionallySizedBox(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppMotion.layout,
                curve: AppMotion.outCurve,
                alignment: AlignmentDirectional(
                  share >= 1 ? 0 : -1 + 2 * before / (1 - share),
                  0,
                ),
                widthFactor: share,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceRaised,
                    borderRadius: AppRadius.brSm,
                  ),
                ),
              ),
            ),
            Row(
              children: [
                for (final (i, tab) in tabs.indexed)
                  Expanded(
                    flex: weights[i],
                    child: _Tab(
                      tab: tab,
                      dark: dark,
                      active: tab.value == selected,
                      tight: tight,
                      onTap: () => onSelected(tab.value),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab<T> extends StatelessWidget {
  final ExpenseSlidingTab<T> tab;
  final bool dark;
  final bool active;
  final bool tight;
  final VoidCallback onTap;

  const _Tab({
    required this.tab,
    required this.dark,
    required this.active,
    required this.tight,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final count = tab.count;
    final ink = active
        ? AppColors.financeInk
        : dark
        ? AppColors.kubaBannerOn
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brSm,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: tight ? AppSpacing.xs : AppSpacing.md,
            ),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (tab.icon case final icon?) ...[
                    Icon(
                      icon,
                      size: AppDimensions.kubaBannerActionIcon,
                      color: active ? AppColors.terreCuite : AppColors.orDoux,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  if (tab.dot case final dot?) ...[
                    Icon(
                      Icons.circle,
                      size: AppDimensions.depStatusDot,
                      color: dot,
                    ),
                    const SizedBox(width: AppSpacing.tight),
                  ],
                  Text(
                    tab.label,
                    style:
                        (tight
                                ? AppTypography.labelMedium
                                : AppTypography.labelLarge)
                            .copyWith(
                              color: ink,
                              fontWeight: active
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                            ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    _Count(count: count, gold: dark && count > 0),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Or quand quelque chose attend, grise sinon (R1).
class _Count extends StatelessWidget {
  final int count;
  final bool gold;

  const _Count({required this.count, required this.gold});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: gold ? AppColors.feeStatusPartialSoft : AppColors.depDayTrack,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      child: Text(
        '$count',
        style: AppTypography.labelSmall.copyWith(
          color: gold ? AppColors.feeStatusPartialInk : AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
