import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/core/components/charts/evolution_line_chart.dart';
import 'package:school_app_flutter/core/components/charts/line_chart_point.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_history.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_dashboard_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/v2/recovery_evolution_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/states/recovery_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Évolution du taux de recouvrement » (Recouvrement v3, § 4.3) : une
/// courbe par devise, jamais additionnées, du début de l'année à aujourd'hui.
/// Le pas (semaine, mois) est celui du serveur ; un point sans rien d'émis
/// n'a pas de taux, la courbe commence au premier qui en a un.
class RecoveryEvolutionPanel extends StatelessWidget {
  final RecoveryEvolutionState state;
  final VoidCallback onRetry;

  const RecoveryEvolutionPanel({
    super.key,
    required this.state,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final evolution = state.evolution;
    final failure = state.failure;
    return EteeloStatsCard(
      title: l10n.recoveryEvolutionTitle,
      subtitle: switch (evolution?.granularity) {
        RecoveryEvolutionGranularity.month => l10n.recoveryEvolutionByMonth,
        _ => l10n.recoveryEvolutionByWeek,
      },
      icon: Icons.show_chart,
      child: switch (state.status) {
        RecoveryLoadStatus.failure when failure != null =>
          RecoveryResultsErrorState(failure: failure, onRetry: onRetry),
        _ when evolution == null => const EteeloSkeletonBox(
          height: AppDimensions.recoveryEvolutionChartHeight,
        ),
        _ => _Curves(evolution: evolution),
      },
    );
  }
}

class _Curves extends StatelessWidget {
  final RecoveryEvolution evolution;

  const _Curves({required this.evolution});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currencies = evolution.currencies;
    final drawn = [
      for (final c in currencies)
        if (_series(c).isNotEmpty) c,
    ];
    if (drawn.isEmpty) {
      return Text(
        l10n.recoveryEvolutionEmpty,
        style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spacingL,
      children: [
        for (final c in drawn) _Curve(currency: c, series: _series(c)),
      ],
    );
  }

  /// Les points de [currency], à partir du premier qui a un taux.
  List<(DateTime, RecoveryEvolutionAmount)> _series(String currency) {
    final all = [
      for (final p in evolution.points)
        for (final a in p.currencies)
          if (a.currency == currency) (p.periodEnd, a),
    ];
    final first = all.indexWhere((e) => e.$2.ratePercent != null);
    return first < 0 ? const [] : all.sublist(first);
  }
}

class _Curve extends StatelessWidget {
  final String currency;
  final List<(DateTime, RecoveryEvolutionAmount)> series;

  const _Curve({required this.currency, required this.series});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = CurrencyTones.accent(currency);
    final last = series.last.$2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppDimensions.spacingS,
      children: [
        Text(
          l10n.recoveryEvolutionCurrent(
            currency,
            last.ratePercent ?? 0,
            MoneyFormat.format(Money.parse(last.paidInCents, currency)),
            MoneyFormat.format(Money.parse(last.dueInCents, currency)),
          ),
          style: AppTextStyles.bodyStrong,
        ),
        Semantics(
          container: true,
          label: l10n.recoveryEvolutionA11y(currency),
          child: SizedBox(
            height: AppDimensions.recoveryEvolutionChartHeight,
            child: EvolutionLineChart(
              lineColor: accent,
              highlightColor: AppColors.terreCuite,
              minY: 0,
              maxY: 100,
              preventCurveOvershoot: true,
              leftLabelFormatter: (v) => '${v.round()} %',
              tooltipLabel: (i) {
                final (day, a) = series[i];
                final rate = a.ratePercent;
                return rate == null
                    ? l10n.recoveryEvolutionNothingDue(formatLocalDay(day))
                    : l10n.recoveryEvolutionTooltip(
                        formatLocalDay(day),
                        rate,
                        MoneyFormat.format(
                          Money.parse(a.paidInCents, currency),
                        ),
                        MoneyFormat.format(Money.parse(a.dueInCents, currency)),
                      );
              },
              points: [
                for (var i = 0; i < series.length; i++)
                  LineChartPoint(
                    label: _shortDay(series[i].$1),
                    value: (series[i].$2.ratePercent ?? 0).toDouble(),
                    isHighlighted: i == series.length - 1,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _shortDay(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}
