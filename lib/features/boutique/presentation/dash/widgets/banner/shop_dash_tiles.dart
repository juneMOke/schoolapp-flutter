import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que chaque tuile ouvre (I2 à I4).
class ShopTileActions {
  final VoidCallback onSales;
  final VoidCallback onStudents;
  final VoidCallback onToDeliver;

  /// `null` : le compte n'ouvre pas Articles et stock.
  final VoidCallback? onStock;

  const ShopTileActions({
    required this.onSales,
    required this.onStudents,
    required this.onToDeliver,
    required this.onStock,
  });
}

/// Quatre chiffres, quatre questions. Sur une ligne dès 820 dp reçus (Q7),
/// deux par deux en dessous, téléphone compris.
class ShopDashTiles extends StatelessWidget {
  final ShopDashboard dashboard;
  final double width;
  final ShopTileActions actions;

  const ShopDashTiles({
    super.key,
    required this.dashboard,
    required this.width,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = dashboard.tiles;
    String count(num v) => formatCount(v.round());
    BannerTile tile({
      required IconData icon,
      required String label,
      required Color accent,
      required List<BannerTileValue> values,
      required String detail,
      required VoidCallback? onTap,
    }) => BannerTile(
      icon: icon,
      label: label,
      accent: accent,
      values: values,
      detail: detail,
      onTap: onTap,
      headArrow: true,
      pressable: true,
      labelLines: 2,
      semanticsLabel: l10n.finDashTileA11y(
        label,
        values.map((v) => v.format(v.value)).join(', '),
        detail,
      ),
    );

    final tiles = [
      tile(
        icon: Icons.payments_outlined,
        label: l10n.shopDashTileRevenue,
        accent: AppColors.finDashTileCdf,
        values: [
          for (final m in ShopDashLabels.francsFirst(
            t.revenue.isEmpty
                ? const [Money(0, 'USD'), Money(0, 'CDF')]
                : t.revenue,
          ))
            BannerTileValue(
              m.amountInCents,
              (v) => MoneyFormat.compact(Money(v.round(), m.currency)),
            ),
        ],
        detail: l10n.shopDashTileRevenueSub(t.saleCount, count(t.saleCount)),
        onTap: actions.onSales,
      ),
      tile(
        icon: Icons.shopping_bag_outlined,
        label: l10n.shopDashTileArticles,
        accent: AppColors.finDashTileUsd,
        values: [BannerTileValue(t.articleCount, count)],
        detail: l10n.shopDashTileArticlesSub(
          t.studentCount,
          count(t.studentCount),
        ),
        onTap: actions.onStudents,
      ),
      tile(
        icon: Icons.back_hand_outlined,
        label: l10n.shopDashTileToDeliver,
        accent: AppColors.orDoux,
        values: [BannerTileValue(t.toDeliverArticles, count)],
        detail: l10n.shopDashTileToDeliverSub(
          t.toDeliverSales,
          count(t.toDeliverSales),
        ),
        onTap: actions.onToDeliver,
      ),
      tile(
        icon: Icons.layers_outlined,
        label: l10n.shopDashTileStock,
        accent: AppColors.finDashTrendDownInk,
        values: [BannerTileValue(t.outOfStock + t.lowStock, count)],
        detail: l10n.shopDashTileStockSub(
          l10n.shopDashOutCount(t.outOfStock, count(t.outOfStock)),
          count(t.lowStock),
        ),
        onTap: actions.onStock,
      ),
    ];

    final arriving = DashboardMotion.of(context).figuresMove;
    final perRow = width >= AppBreakpoints.searchUnfoldMin ? 4 : 2;
    final gap = width < AppBreakpoints.detailCompactMax
        ? AppSpacing.sm
        : AppSpacing.md;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) SizedBox(height: gap),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + perRow; j++) ...[
                  if (j > i) SizedBox(width: gap),
                  Expanded(
                    child: DashboardArrival(
                      index: j + 1,
                      enabled: arriving,
                      child: tiles[j],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
