import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_band.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_card_data.dart';
import 'package:school_app_flutter/core/theme/currency_tones.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_dashboard.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tuile par devise reçue — **jamais additionnées** — puis le compteur de
/// reçus, seul chiffre inter-devises de l'écran parce que c'est un compte.
class FeesKpiBand extends StatelessWidget {
  final FeesDashboard dashboard;

  const FeesKpiBand({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = FeesLabels.inCurrencyOrder(
      dashboard.currencies,
      (b) => b.currency,
    );
    const receiptsAccent = DashboardSense.attente;
    final mixed =
        blocks.fold<int>(0, (sum, b) => sum + b.receiptCount) >
        dashboard.receiptCount;

    return Semantics(
      container: true,
      label: l10n.feesKpiBandA11y,
      child: EteeloKpiBand(
        cards: [
          for (final block in blocks) _currencyCard(block, context, l10n),
          EteeloKpiCardData(
            label: l10n.feesKpiReceipts,
            value: dashboard.receiptCount,
            accent: receiptsAccent,
            accentSoft: receiptsAccent,
            icon: Icons.receipt_long_outlined,
            filledBackground: DashboardTones.pave(receiptsAccent),
            subline: mixed
                ? l10n.feesKpiReceiptsMixed
                : l10n.feesKpiReceiptsSubline,
          ),
        ],
      ),
    );
  }

  EteeloKpiCardData _currencyCard(
    FeesCurrencyBlock block,
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final accent = CurrencyTones.accent(block.currency);
    final trend = block.trend;
    final previous = trend.previous;
    final percent = trend.percent;
    final count = l10n.feesKpiReceiptCount(block.receiptCount);

    final subline = switch (trend.unavailableReason) {
      FeesTrendUnavailableReason.notStarted => l10n.feesTrendNotStarted,
      FeesTrendUnavailableReason.beforeSchoolYear =>
        '$count · ${l10n.feesTrendBeforeSchoolYear}',
      _ when previous != null =>
        '$count · ${l10n.feesKpiPrevious(FeesLabels.shortSpan(previous, context), FeesLabels.money(previous.total, block.currency))}',
      _ => count,
    };

    return EteeloKpiCardData(
      label: l10n.feesKpiCollected(
        FeesLabels.currencyName(block.currency, l10n),
      ),
      valueText: FeesLabels.money(block.total, block.currency),
      accent: accent,
      accentSoft: accent,
      icon: Icons.account_balance_wallet_outlined,
      filledBackground: CurrencyTones.pave(block.currency),
      filledSecondaryInk: DashboardTones.encreSecondeValeur(accent),
      subline: subline,
      // Une tendance nulle n'a pas de flèche : ni hausse ni baisse. L'encart
      // « Tendance » la dit stable.
      trend: percent == null || percent == 0
          ? null
          : EteeloKpiTrend(
              rising: percent > 0,
              label: FeesLabels.percent(percent, l10n),
            ),
    );
  }
}
