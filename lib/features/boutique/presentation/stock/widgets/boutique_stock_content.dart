import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/catalog_carry_over.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_level_labels.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_movements_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/articles_view.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/local_gestures_notice.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_actions.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_banner.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_tabs.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_tiles.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_grid_view.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/movements/movements_view.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/states/stock_catalog_empty.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le catalogue lu : bandeau, puis l'onglet choisi, qui monte en
/// apparaissant. Un catalogue vide n'a ni tuiles ni onglets (Q6).
class BoutiqueStockContent extends StatelessWidget {
  final BoutiqueStockState state;
  final BoutiqueStockGestures gestures;
  final bool canManage;
  final ValueChanged<BoutiqueStockTab> onTab;
  final ValueChanged<CatalogCarryOver> onCarried;

  const BoutiqueStockContent({
    super.key,
    required this.state,
    required this.gestures,
    required this.canManage,
    required this.onTab,
    required this.onCarried,
  });

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _build(context, box.maxWidth));

  Widget _build(BuildContext context, double width) {
    final cubit = context.read<BoutiqueStockCubit>();
    final grid = context.watch<PriceGridCubit>().state;
    final moves = context.watch<StockMovementsCubit>().state;
    final shelf = state.shelf!;
    final empty = shelf.isEmpty;
    final tab = state.tab;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BoutiqueStockBanner(
          pageWidth: width,
          actions: BoutiqueStockActions(
            tab: tab,
            catalogEmpty: empty,
            editingPrices: grid.editing,
            pageWidth: width,
            gestures: gestures,
          ),
          tiles: empty || tab != BoutiqueStockTab.articles
              ? null
              : BoutiqueStockTiles(
                  shelf: shelf,
                  selected: state.tile,
                  pageWidth: width,
                  onTile: cubit.toggleTile,
                ),
          tabs: empty
              ? null
              : BoutiqueStockTabs(
                  selected: tab,
                  short: width < AppBreakpoints.dataTableCardsMax,
                  movements: moves.total,
                  onSelected: onTab,
                ),
        ),
        const SizedBox(height: AppSpacing.sectionGap),
        if (!gestures.online) ...[
          StockNote(
            icon: Icons.cloud_off_outlined,
            text: AppLocalizations.of(context)!.boutiqueStockOfflineNote,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (shelf.gestures.isNotEmpty && tab != BoutiqueStockTab.prices) ...[
          LocalGesturesNotice(gestures: shelf.gestures),
          const SizedBox(height: AppSpacing.lg),
        ],
        if (empty)
          StockCatalogEmpty(
            academicYearId: state.year!.academicYear.id,
            onCreate: gestures.create,
            online: gestures.online,
            onCarried: onCarried,
          )
        else
          EteeloEntrance(
            key: ValueKey(tab),
            index: 0,
            duration: AppMotion.tabContent,
            offsetY: AppDimensions.finFeesNoticeRise,
            curve: AppMotion.glide,
            child: _tab(context, width, grid, moves),
          ),
      ],
    );
  }

  Widget _tab(
    BuildContext context,
    double width,
    PriceGridState grid,
    StockMovementsState moves,
  ) {
    final shelf = state.shelf!;
    final year = state.year!;
    return switch (state.tab) {
      BoutiqueStockTab.articles => ArticlesView(
        state: state,
        shelf: shelf,
        cubit: context.read<BoutiqueStockCubit>(),
        gestures: gestures,
        pageWidth: width,
      ),
      BoutiqueStockTab.prices => PriceGridView(
        shelf: shelf,
        year: year,
        grid: grid,
        cubit: context.read<PriceGridCubit>(),
        pageWidth: width,
        canManage: canManage,
        onStart: gestures.online ? gestures.editPrices : null,
      ),
      BoutiqueStockTab.movements => MovementsView(
        state: moves,
        cubit: context.read<StockMovementsCubit>(),
        levelNames: boutiqueLevelLabels(year),
        currencyOf: (id) =>
            (shelf.find(id) ?? shelf.articles.firstOrNull)?.currency ?? '',
        onReconnect: () =>
            context.read<AuthBloc>().add(const AuthLogoutRequested()),
      ),
    };
  }
}
