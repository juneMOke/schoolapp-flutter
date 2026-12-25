import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_overtitle.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero_tile.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_period_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : titre, « Nouvelle dépense », période, quatre tuiles-filtres.
class ExpenseHero extends StatelessWidget {
  final ExpenseRegisterV2State state;

  /// `null` : le compte ne crée ni ne déclare.
  final VoidCallback? onCreate;
  final ValueChanged<ExpenseRegisterPeriod> onPeriod;
  final ValueChanged<ExpenseTile> onTile;

  const ExpenseHero({
    super.key,
    required this.state,
    required this.onCreate,
    required this.onPeriod,
    required this.onTile,
  });

  static const _tiles = [
    ExpenseTile.disbursed,
    ExpenseTile.toPay,
    ExpenseTile.pending,
    ExpenseTile.toVisa,
  ];

  String _detail(AppLocalizations l10n, ExpenseTile tile) {
    final tiles = state.view.tiles;
    final count = tiles[tile]?.count ?? 0;
    return switch (tile) {
      ExpenseTile.disbursed => l10n.depRegTileDisbursedDetail(count),
      ExpenseTile.toPay => l10n.depRegTileToPayDetail(count),
      ExpenseTile.pending => l10n.depRegTilePendingDetail(count),
      ExpenseTile.toVisa || ExpenseTile.flagged => l10n.depRegTileToVisaDetail(
        count,
        tiles[ExpenseTile.flagged]?.count ?? 0,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showTiles =
        !state.isFirstLoad && state.status != ExpenseRegisterStatus.failure;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= AppBreakpoints.detailCompactMax;
        final perRow = box.maxWidth >= AppBreakpoints.sideBySideMin ? 4 : 2;
        final create = onCreate == null
            ? null
            : KubaBannerAction(
                label: l10n.expenseNewAction,
                icon: Icons.add_rounded,
                primary: true,
                onPressed: onCreate,
              );
        final head = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            KubaBannerOvertitle(l10n.depRegOvertitle),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.depRegTitle,
              style: AppTypography.serifTitle.copyWith(
                color: AppColors.kubaBannerOn,
                fontSize: wide
                    ? AppDimensions.finBillHeroTitle
                    : AppDimensions.feBannerTitleCompact,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.depRegSubtitle,
              style: AppTypography.finance.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        );
        return KubaBanner(
          stripe: false,
          goldFilet: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: head),
                    if (create != null) ...[
                      const SizedBox(width: AppSpacing.lg),
                      create,
                    ],
                  ],
                )
              else ...[
                head,
                if (create != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: create,
                  ),
                ],
              ],
              const SizedBox(height: AppSpacing.md),
              ExpensePeriodTabs(
                period: state.period,
                range: state.view.range,
                today: state.today,
                yearStart: state.snapshot.yearStart,
                overridden: state.origin != null,
                onChanged: onPeriod,
              ),
              // Chargement et erreur : le bandeau reste, sans ses tuiles (§05).
              if (showTiles) const SizedBox(height: AppSpacing.md),
              if (showTiles)
                for (var i = 0; i < _tiles.length; i += perRow) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var j = i; j < i + perRow; j++) ...[
                          if (j > i) const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ExpenseHeroTile(
                              tile: _tiles[j],
                              totals: state.view.tiles[_tiles[j]],
                              detail: _detail(l10n, _tiles[j]),
                              active: state.filter.activeTile == _tiles[j],
                              onTap: () => onTile(_tiles[j]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
            ],
          ),
        );
      },
    );
  }
}
