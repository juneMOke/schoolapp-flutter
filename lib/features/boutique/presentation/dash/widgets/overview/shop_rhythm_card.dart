import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rythme d'une caisse (R7) : une barre par jour ou par semaine, les
/// annulées en rouge sous l'axe. Toucher une barre ouvre ses ventes (I5).
class ShopRhythmCard extends StatelessWidget {
  final ShopDashboard dashboard;
  final ShopRhythm rhythm;
  final ValueChanged<ShopBar> onBar;

  const ShopRhythmCard({
    super.key,
    required this.dashboard,
    required this.rhythm,
    required this.onBar,
  });

  /// Combien de libellés sous l'axe, au plus, pour qu'ils ne se touchent pas.
  static const int _maxLabels = 9;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final usd = rhythm.currency == 'USD';
    final ink = usd ? AppColors.finDashUsd : AppColors.finDashCdf;
    final bars = rhythm.bars;
    final today = dashboard.period == ShopPeriod.today;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            usd ? AppColors.finDashUsdWash : AppColors.finDashCdfWash,
            AppColors.surfaceRaised,
          ],
        ),
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: usd
              ? AppColors.finDashUsdWashBorder
              : AppColors.finDashCdfWashBorder,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, ink),
            const SizedBox(height: AppSpacing.sm),
            if (bars.every(
              (b) => b.amountInCents == 0 && b.cancelledInCents == 0,
            ))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Text(
                  l10n.shopDashNoSale,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              Semantics(
                label: l10n.shopDashSeeSales,
                child: CycleBarChart(
                  items: [
                    for (final (i, bar) in bars.indexed)
                      BarChartItem(
                        label: _label(bar, i, l10n),
                        value: bar.amountInCents / 100,
                        color: today && i == bars.length - 1
                            ? AppColors.finDashToday
                            : ink,
                        below: bar.cancelledInCents / 100,
                        belowColor: AppColors.finDashCancel,
                      ),
                  ],
                  showLeftAxis: false,
                  showBelowAxis: true,
                  // Peu de barres : chacune dit son montant (maquette).
                  showValueLabels: bars.length <= _maxLabels,
                  valueLabelFormatter: (v) => ShopDashLabels.barValue(
                    Money((v * 100).round(), rhythm.currency),
                  ),
                  onBarTap: (i) => onBar(bars[i]),
                  barStagger: AppMotion.dashBarStagger,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// « mar 1 » quand il y a la place, le numéro du jour sinon.
  String _label(ShopBar bar, int i, AppLocalizations l10n) {
    final length = rhythm.bars.length;
    if (length <= _maxLabels && !rhythm.weekly) {
      return DashLabels.weekdayShort(bar.from, l10n);
    }
    final every = (length / _maxLabels).ceil();
    if (i % every != 0 && i != length - 1) return '';
    return rhythm.weekly
        ? ShopDashLabels.dayMonth(bar.from)
        : '${bar.from.day}';
  }

  Widget _head(AppLocalizations l10n, Color ink) {
    final trend = rhythm.trendPercent;
    final up = (trend ?? 0) >= 0;
    final trendInk = up ? AppColors.finDashPaidInk : AppColors.finDashCancel;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              DashLabels.till(rhythm.currency, l10n),
              style: AppTypography.bodyMedium.copyWith(color: ink),
            ),
            Text(
              MoneyFormat.compact(Money(rhythm.totalInCents, rhythm.currency)),
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.financeInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (trend != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: up
                      ? AppColors.finDashPaidFill
                      : AppColors.finDashCancelSoft,
                  borderRadius: AppRadius.brPill,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs / 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        up
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: AppDimensions.finDashMethodIcon,
                        color: trendInk,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        DashLabels.percent(trend, l10n),
                        style: AppTypography.labelSmall.copyWith(
                          color: trendInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        if (dashboard.hasComparison)
          Text(
            l10n.finDashVersus(
              ShopDashLabels.against(dashboard, l10n),
              MoneyFormat.compact(
                Money(rhythm.previousInCents, rhythm.currency),
              ),
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
      ],
    );
  }
}
