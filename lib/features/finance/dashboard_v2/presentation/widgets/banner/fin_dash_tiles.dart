import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dashboard.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre tuiles du bandeau (R1) : caisse dollars, caisse francs, mobile
/// money (compte séparé), équivalent « indicatif ». Sans chiffres encore
/// (chargement), elles restent et comptent depuis 0.
class FinDashTiles extends StatelessWidget {
  final FinDashboard? dashboard;

  /// La lecture a échoué sans rien laisser à montrer : « — », pas zéro.
  final bool failed;
  final double width;
  final ValueChanged<String>? onTill;
  final VoidCallback? onMobileMoney;

  const FinDashTiles({
    super.key,
    required this.dashboard,
    this.failed = false,
    required this.width,
    required this.onTill,
    required this.onMobileMoney,
  });

  static String Function(num) _money(String currency, {String prefix = ''}) =>
      (v) => '$prefix${MoneyFormat.compact(Money(v.round(), currency))}';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = dashboard;
    final unknown = failed && d == null;
    String Function(num) shown(String Function(num) format) =>
        unknown ? (_) => l10n.finDashNoValue : format;
    Widget till(String currency, Color accent) {
      final t = d?.till(currency);
      final amount = t?.amount.amountInCents ?? 0;
      final count = t?.receiptCount ?? 0;
      final percent = t?.trend.percent;
      final detail = unknown
          ? l10n.finDashNoValue
          : l10n.finDashCashReceipts(count, formatCount(count));
      return BannerTile(
        icon: Icons.account_balance_wallet_outlined,
        label: FinDashLabels.till(currency, l10n),
        accent: accent,
        values: [BannerTileValue(amount, shown(_money(currency)))],
        detail: detail,
        trend: percent == null
            ? null
            : BannerTrendPill(
                percent: percent,
                text: FinDashLabels.percent(percent, l10n),
              ),
        onTap: d == null || onTill == null ? null : () => onTill!(currency),
        semanticsLabel: l10n.finDashTileA11y(
          FinDashLabels.till(currency, l10n),
          shown(_money(currency))(amount),
          detail,
        ),
      );
    }

    final mm = d?.mobileMoney;
    final mmAmounts = DashLabels.byCurrency(
      mm?.amounts ?? const <Money>[],
      (m) => m.currency,
    );
    final mmDetail = unknown
        ? l10n.finDashNoValue
        : l10n.finDashConfirmedPayments(
            mm?.count ?? 0,
            formatCount(mm?.count ?? 0),
          );
    final mmTile = BannerTile(
      icon: Icons.phone_android_rounded,
      label: l10n.finDashMobileMoney,
      accent: AppColors.finDashTileMm,
      tag: BannerTileTag(
        l10n.finDashSeparateAccount,
        fill: AppColors.finDashTagMmFill,
        ink: AppColors.finDashTagMmInk,
        border: AppColors.finDashTileMm,
      ),
      values: [
        if (mmAmounts.isEmpty) BannerTileValue(0, shown(_money('USD'))),
        for (final (i, m) in mmAmounts.indexed)
          BannerTileValue(
            m.amountInCents,
            _money(m.currency, prefix: i == 0 ? '' : '+ '),
          ),
      ],
      detail: mmDetail,
      onTap: d == null ? null : onMobileMoney,
      restArrow: true,
      semanticsLabel: l10n.finDashTileA11y(
        l10n.finDashMobileMoney,
        unknown ? l10n.finDashNoValue : FinDashLabels.amounts(mmAmounts, l10n),
        mmDetail,
      ),
    );

    final eq = d?.equivalent;
    final eqAmount = eq?.amount ?? const Money(0, 'USD');
    // Sans taux USD→CDF, le serveur ne somme rien (avenant C4) : « — », pas
    // un « ≈ 0 $ » qui se lirait comme une caisse vide.
    final noRate = d != null && eq == null;
    final eqDetail = unknown
        ? l10n.finDashNoValue
        : noRate
        ? l10n.finDashEquivalentNoRate
        : l10n.finDashEquivalentDetail;
    final eqText = noRate || unknown
        ? l10n.finDashNoValue
        : '≈ ${FinDashLabels.rounded(eqAmount)}';
    final eqTile = BannerTile(
      icon: Icons.swap_horiz_rounded,
      label: l10n.finDashEquivalent,
      accent: AppColors.finDashTileEquivalent,
      tag: BannerTileTag(
        l10n.finDashIndicative,
        fill: AppColors.finDashTagGoldFill,
        ink: AppColors.orDoux,
        border: AppColors.orDoux,
      ),
      values: [
        BannerTileValue(
          eqAmount.amountInCents,
          noRate || unknown
              ? (_) => l10n.finDashNoValue
              : (v) =>
                    '≈ ${FinDashLabels.rounded(Money(v.round(), eqAmount.currency))}',
        ),
      ],
      detail: eqDetail,
      semanticsLabel: l10n.finDashTileA11y(
        l10n.finDashEquivalent,
        eqText,
        '${l10n.finDashIndicative}, $eqDetail',
      ),
    );

    final arriving = DashboardMotion.of(context).figuresMove;
    final tiles = [
      till('USD', AppColors.finDashTileUsd),
      till('CDF', AppColors.finDashTileCdf),
      mmTile,
      eqTile,
    ];
    final arrived = [
      for (final (i, t) in tiles.indexed)
        DashboardArrival(index: i + 1, enabled: arriving, child: t),
    ];

    // Une ligne dès 976 reçus, 2 × 2 dès 760 (Q7), l'une sous l'autre sinon.
    final perRow = width >= AppBreakpoints.sideBySideMin
        ? 4
        : width >= AppBreakpoints.detailCompactMax
        ? 2
        : 1;
    if (perRow == 1) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, t) in arrived.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            t,
          ],
        ],
      );
    }
    final rows = <Widget>[];
    for (var i = 0; i < arrived.length; i += perRow) {
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = i; j < i + perRow; j++) ...[
                if (j > i) const SizedBox(width: AppSpacing.md),
                Expanded(child: arrived[j]),
              ],
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, r) in rows.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          r,
        ],
      ],
    );
  }
}
