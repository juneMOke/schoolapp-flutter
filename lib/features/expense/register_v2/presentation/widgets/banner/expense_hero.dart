import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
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
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero_frame.dart';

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
    final off = tiles[tile]?.offExpenseCount ?? 0;
    final detail = switch (tile) {
      ExpenseTile.disbursed => l10n.depRegTileDisbursedDetail(count),
      ExpenseTile.toPay => l10n.depRegTileToPayDetail(count),
      ExpenseTile.pending => l10n.depRegTilePendingDetail(count),
      ExpenseTile.toVisa || ExpenseTile.flagged => l10n.depRegTileToVisaDetail(
        count,
        tiles[ExpenseTile.flagged]?.count ?? 0,
      ),
    };
    return off == 0 ? detail : '$detail · ${l10n.depValOffExpense(off)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.md);
    return ExpenseHeroFrame(
      overtitle: l10n.depRegOvertitle,
      foot: AppDimensions.depHeroFoot,
      title: l10n.depRegTitle,
      subtitle: l10n.depRegSubtitle,
      action: onCreate == null
          ? null
          : KubaBannerAction(
              label: l10n.expenseNewAction,
              icon: Icons.add_rounded,
              primary: true,
              height: AppDimensions.depHeroAction,
              labelStyle: AppTypography.depAction,
              glow: const [
                BoxShadow(
                  color: AppColors.depActionGlow,
                  blurRadius: AppSpacing.lg,
                  offset: Offset(0, AppSpacing.xs),
                ),
              ],
              onPressed: onCreate,
            ),
      children: [
        gap,
        ExpensePeriodTabs(
          period: state.period,
          range: state.view.range,
          today: state.today,
          yearStart: state.snapshot.yearStart,
          overridden: state.origin != null,
          onChanged: onPeriod,
        ),
        // Chargement et erreur : le bandeau reste, sans ses tuiles (§05).
        if (!state.isFirstLoad &&
            state.status != ExpenseRegisterStatus.failure) ...[
          gap,
          ExpenseTileGrid(
            tiles: [
              for (final tile in _tiles)
                ExpenseHeroTile(
                  tile: tile,
                  totals: state.view.tiles[tile],
                  detail: _detail(l10n, tile),
                  active: state.filter.activeTile == tile,
                  onTap: () => onTile(tile),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
