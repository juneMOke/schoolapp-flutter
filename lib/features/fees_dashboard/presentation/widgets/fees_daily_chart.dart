import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/bar_chart_item.dart';
import 'package:school_app_flutter/core/components/charts/cycle_bar_chart.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/finance_stats_empty_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La progression d'**une** devise, barre par barre — **jours vides compris**
/// (FRA-07) : retirer les jours sans encaissement ferait paraître la série
/// plus régulière qu'elle n'est. Le jour courant est en relief.
class FeesDailyChart extends StatelessWidget {
  final FeesCurrencyBlock block;
  final String granularity;

  /// La période comptée est une journée : la série montre aussi les six
  /// jours précédents, et il faut le dire.
  final bool dayWindow;

  const FeesDailyChart({
    super.key,
    required this.block,
    required this.granularity,
    required this.dayWindow,
  });

  /// Au-delà, les étiquettes de l'axe se couchent.
  static const int _rotateLabelsBeyond = 12;

  /// Jusque-là, chaque barre porte sa valeur ; au-delà, seule la courante.
  static const int _labelAllBarsUpTo = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = block.currency;
    final accent = CurrencyTones.accent(currency);
    final series = block.series;
    final title = l10n.feesDailyTitle(FeesLabels.currencyName(currency, l10n));
    final subtitle = dayWindow ? l10n.feesDailyLastSevenDays : null;

    if (series.every((bucket) => bucket.total == 0)) {
      return EteeloStatsCard(
        title: title,
        subtitle: subtitle,
        icon: Icons.trending_up_rounded,
        tone: accent,
        child: FinanceStatsEmptyState(
          message: l10n.feesDailyEmpty(FeesLabels.currencyName(currency, l10n)),
          hint: l10n.feesDailyEmptyHint,
          semanticLabel: l10n.feesDailyEmpty(
            FeesLabels.currencyName(currency, l10n),
          ),
        ),
      );
    }

    return EteeloStatsCard(
      title: title,
      subtitle: subtitle,
      icon: Icons.trending_up_rounded,
      tone: accent,
      child: Semantics(
        container: true,
        label: l10n.feesDailyA11y(FeesLabels.currencyName(currency, l10n)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // La place d'une barre décide de ce qu'on écrit : une valeur en
            // francs (« 4 028 500 FC ») chevauche sa voisine sous ce seuil.
            final slot = constraints.maxWidth / series.length;
            return CycleBarChart(
              items: [
                for (final bucket in series)
                  BarChartItem(
                    label: FeesLabels.bucketLabel(bucket.key, granularity),
                    value: bucket.total.toDouble(),
                    color: bucket.current ? AppColors.terreCuite : accent,
                  ),
              ],
              highlightedIndexes: {
                for (var i = 0; i < series.length; i++)
                  if (series[i].current) i,
              },
              verticalBottomLabels:
                  series.length > _rotateLabelsBeyond ||
                  slot < AppDimensions.feesChartAxisSlotMin,
              showValueLabels:
                  series.length <= _labelAllBarsUpTo &&
                  slot >= AppDimensions.feesChartValueSlotMin,
              labelHighlightedBars: true,
              showLeftAxis: false,
              gridDivisions: 2,
              minimumBarHeight: 0,
              valueLabelFormatter: (value) => value == 0
                  ? ''
                  : MoneyFormat.compact(Money.parse(value.round(), currency)),
            );
          },
        ),
      ),
    );
  }
}
