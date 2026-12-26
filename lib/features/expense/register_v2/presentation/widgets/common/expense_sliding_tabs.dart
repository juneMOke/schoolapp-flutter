import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_row.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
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

/// Des onglets à leur largeur ; le fond blanc glisse sous l'onglet choisi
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
  Widget build(BuildContext context) {
    final narrow = ExpenseLayout.isNarrow(context);
    final index = tabs.indexWhere((t) => t.value == selected);
    final still = MediaQuery.disableAnimationsOf(context);
    final pill = dark ? AppDimensions.depTabsPill : AppDimensions.depSegment;
    final tray = dark
        ? AppDimensions.depTabsTray
        : AppDimensions.depSegment + 2 * AppDimensions.depSegmentPad;
    final radius = dark ? AppRadius.brLg : AppRadius.brMd;
    final row = TweenAnimationBuilder<double>(
      tween: Tween(end: index.toDouble()),
      duration: still ? Duration.zero : AppMotion.layout,
      curve: AppMotion.outCurve,
      builder: (context, position, _) => ExpenseSlidingRow(
        position: position,
        pillHeight: pill,
        fill: dark && narrow,
        pill: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: dark
                ? AppRadius.brMd
                : const BorderRadius.all(AppRadius.sm),
            boxShadow: AppElevation.shadowKpi,
          ),
        ),
        tabs: [
          for (final tab in tabs)
            _Tab(
              tab: tab,
              dark: dark,
              active: tab.value == selected,
              tight: narrow,
              onTap: () => onSelected(tab.value),
            ),
        ],
      ),
    );
    // Le plateau est dessiné à sa hauteur ; la cible en garde 48.
    final frame = Stack(
      children: [
        Positioned.fill(
          child: Center(
            child: Container(
              height: tray,
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.enrollmentBannerTabTray
                    : AppColors.depDayTrack,
                borderRadius: radius,
                border: dark
                    ? Border.all(color: AppColors.calendarBannerTileBorder)
                    : null,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: dark ? AppSpacing.tight : AppDimensions.depSegmentPad,
            vertical: dark ? AppSpacing.xs : 0,
          ),
          child: row,
        ),
      ],
    );
    return dark && narrow ? frame : IntrinsicWidth(child: frame);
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
              horizontal: dark
                  ? (tight ? AppSpacing.sm : AppDimensions.depTilePadH)
                  : AppSpacing.md,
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
                        (dark
                                ? AppTypography.depAction.copyWith(
                                    fontSize: tight ? 13.5 : null,
                                  )
                                : AppTypography.depControl)
                            .copyWith(
                              color: ink,
                              fontWeight: active || dark
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                  ),
                  if (count != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    _Count(
                      count: count,
                      gold: dark && count > 0,
                      full: dark && !active,
                    ),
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

  /// Pleine sur le bandeau, pâle sur l'onglet ouvert.
  final bool full;

  const _Count({required this.count, required this.gold, required this.full});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: !gold
          ? AppColors.depDayTrack
          : full
          ? AppColors.feeStatusPartial
          : AppColors.feeStatusPartialSoft,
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
          color: !gold
              ? AppColors.textSecondary
              : full
              ? AppColors.kubaBannerOn
              : AppColors.feeStatusPartialInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
