import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_segments.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/banner/shop_dash_tiles.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_banner_inset.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : titre, « Nouvelle vente », période, tuiles et onglets. Il reste
/// en place sous un chargement, un vide ou une erreur : la période est
/// souvent ce qui en fait sortir.
class ShopDashBanner extends StatelessWidget {
  /// `null` pendant le chargement et en erreur : les tuiles s'absentent.
  final ShopDashboard? dashboard;
  final ShopDashAddress address;
  final double width;
  final ValueChanged<ShopPeriod> onPeriod;
  final ValueChanged<ShopDashView> onView;
  final ShopTileActions actions;

  /// `null` : le compte n'encaisse pas.
  final VoidCallback? onNewSale;

  const ShopDashBanner({
    super.key,
    required this.dashboard,
    required this.address,
    required this.width,
    required this.onPeriod,
    required this.onView,
    required this.actions,
    required this.onNewSale,
  });

  static const _periods = [
    ShopPeriod.today,
    ShopPeriod.week,
    ShopPeriod.month,
    ShopPeriod.year,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final narrow = width < AppBreakpoints.detailCompactMax;
    final d = dashboard;
    return KubaBanner(
      stripe: false,
      goldFilet: true,
      child: Padding(
        padding: narrow ? EdgeInsets.zero : BoutiqueBannerInset.wide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _head(l10n, narrow),
            const SizedBox(height: AppSpacing.lg),
            _period(l10n),
            if (d != null) ...[
              const SizedBox(height: AppSpacing.lg),
              ShopDashTiles(dashboard: d, width: width, actions: actions),
            ],
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: KubaBannerTabs<ShopDashView>(
                semanticsLabel: l10n.shopDashViewsA11y,
                expand: narrow,
                selected: address.view,
                onSelected: onView,
                tabs: [
                  KubaBannerTab(
                    value: ShopDashView.overview,
                    label: narrow
                        ? l10n.finDashViewOverviewShort
                        : l10n.finDashViewOverview,
                    icon: Icons.grid_view_rounded,
                  ),
                  KubaBannerTab(
                    value: ShopDashView.journal,
                    label: narrow
                        ? l10n.finDashViewJournalShort
                        : l10n.shopDashJournal,
                    icon: Icons.receipt_long_outlined,
                    count: d == null
                        ? null
                        : d.tiles.saleCount + d.todo.cancelledCount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool narrow) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KubaBannerOvertitle(l10n.shopDashOvertitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.shopDashTitle,
          style: AppTypography.serifTitle.copyWith(
            color: AppColors.kubaBannerOn,
            fontSize: narrow
                ? AppTypography.headlineMedium.fontSize
                : AppTypography.headlineLarge.fontSize,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.shopDashIntroWidth,
          ),
          child: Text(
            l10n.shopDashIntro,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ),
      ],
    );
    final open = onNewSale;
    if (open == null) return texts;
    final button = KubaButton(
      label: l10n.shopDashNewSale,
      icon: Icons.add_rounded,
      height: AppDimensions.minTouchTarget,
      onPressed: open,
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          texts,
          const SizedBox(height: AppSpacing.md),
          button,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: texts),
        const SizedBox(width: AppSpacing.lg),
        button,
      ],
    );
  }

  Widget _period(AppLocalizations l10n) {
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final d = dashboard;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedTabFilter<ShopPeriod>(
          semanticsLabel: l10n.finDashPeriodA11y,
          style: kubaBannerSegments,
          selected: address.dashPeriod,
          onSelected: onPeriod,
          options: [
            for (final p in _periods)
              SegmentedTabOption(
                value: p,
                label: ShopDashLabels.period(p, l10n),
              ),
          ],
        ),
        if (d != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '${ShopDashLabels.period(d.period, l10n)} ',
                        style: style.copyWith(
                          color: AppColors.kubaBannerOn,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: l10n.shopDashCaption(
                          ShopDashLabels.caption(d, l10n),
                        ),
                      ),
                    ],
                  ),
                  style: style,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
