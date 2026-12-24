import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_two_up.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_rhythm_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc C : un graphique par caisse, côte à côte en large.
class ShopRhythmPanel extends StatelessWidget {
  final ShopDashboard dashboard;
  final double width;
  final void Function(String currency, ShopBar bar) onBar;

  const ShopRhythmPanel({
    super.key,
    required this.dashboard,
    required this.width,
    required this.onBar,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final detail = dashboard.period == ShopPeriod.today
        ? l10n.shopDashLastSevenDays
        : ShopDashLabels.detail(dashboard, l10n);
    return ResultsPanel(
      icon: Icons.trending_up_rounded,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.shopDashRhythmTitle,
      subtitle: dashboard.rhythm.any((r) => r.weekly)
          ? l10n.shopDashRhythmWeek(detail)
          : l10n.shopDashRhythmDay(detail),
      child: DashboardTwoUp(
        width: width,
        children: [
          for (final rhythm in dashboard.rhythm)
            ShopRhythmCard(
              dashboard: dashboard,
              rhythm: rhythm,
              onBar: (bar) => onBar(rhythm.currency, bar),
            ),
        ],
      ),
    );
  }
}
