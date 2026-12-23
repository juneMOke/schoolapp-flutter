import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le rythme d'une caisse (R5) : une barre par jour (ou par semaine, selon le
/// `step` du serveur), les annulations en rouge sous l'axe ; « Aujourd'hui »
/// met le jour en relief. Toucher une barre ouvre le journal de ce jour.
class FinDashRhythmCard extends StatelessWidget {
  final FinDashboard dashboard;
  final String currency;
  final ValueChanged<FinRhythmPoint> onBar;

  const FinDashRhythmCard({
    super.key,
    required this.dashboard,
    required this.currency,
    required this.onBar,
  });

  /// Combien de libellés sous l'axe, au plus, pour qu'ils ne se touchent pas.
  static const int _maxLabels = 9;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = dashboard;
    final till = d.till(currency);
    final ink = FinDashLook.ink(currency);
    final points = d.seriesOf(currency)?.points ?? const <FinRhythmPoint>[];
    final today = d.period == FinDashPeriod.today;
    final every = (points.length / _maxLabels).ceil().clamp(1, 1 << 20);
    String label(FinRhythmPoint p, int i) {
      if (today) return FinDashLabels.weekdayShort(p.date, l10n);
      // Le premier, puis un sur [every], et toujours le dernier.
      final shown = i % every == 0 || i == points.length - 1;
      return shown ? '${p.date.day}' : '';
    }

    final items = [
      for (final (i, p) in points.indexed)
        BarChartItem(
          label: label(p, i),
          value: p.amountInCents / 100,
          color: today && p.current ? AppColors.finDashToday : ink,
          below: p.cancelledInCents / 100,
          belowColor: AppColors.finDashCancel,
        ),
    ];
    final highlighted = {
      for (final (i, p) in points.indexed)
        if (p.current) i,
    };
    final trend = till.trend.percent;
    final previous = till.trend.previousInCents;
    final valueStyle = AppTypography.titleLarge.copyWith(
      color: ink,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [FinDashLook.wash(currency), AppColors.surfaceRaised],
        ),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: FinDashLook.washBorder(currency)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  FinDashLabels.till(currency, l10n),
                  style: AppTypography.bodyMedium.copyWith(color: ink),
                ),
                Text(MoneyFormat.compact(till.amount), style: valueStyle),
                if (trend != null) _Trend(percent: trend),
              ],
            ),
            if (previous != null)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  l10n.finDashVersus(
                    FinDashLabels.against(d, l10n),
                    MoneyFormat.compact(Money(previous, currency)),
                  ),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            if (points.every(
              (p) => p.amountInCents == 0 && p.cancelledInCents == 0,
            ))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: Text(
                  l10n.finDashRhythmEmpty,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              )
            else
              Semantics(
                label: l10n.finDashRhythmHint,
                child: CycleBarChart(
                  items: items,
                  highlightedIndexes: highlighted,
                  showLeftAxis: false,
                  showBelowAxis: true,
                  valueLabelFormatter: (v) =>
                      MoneyFormat.compact(Money((v * 100).round(), currency)),
                  onBarTap: (i) => onBar(points[i]),
                  barStagger: AppMotion.dashBarStagger,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// La tendance sur fond clair : vert si la caisse monte, rouge sinon.
class _Trend extends StatelessWidget {
  final int percent;

  const _Trend({required this.percent});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final up = percent >= 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: up ? AppColors.finDashPaidFill : AppColors.finDashCancelSoft,
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Text(
          '${up ? '↗' : '↘'} ${FinDashLabels.percent(percent, l10n)}',
          style: AppTypography.labelSmall.copyWith(
            color: up ? AppColors.finDashPaidInk : AppColors.finDashCancel,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
