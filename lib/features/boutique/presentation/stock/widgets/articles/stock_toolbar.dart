import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/boutique_choice_chip.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La recherche, la bascule Cartes / Liste, les familles avec leur nombre et
/// la puce rouge de la tuile active.
class StockToolbar extends StatefulWidget {
  final BoutiqueStockState state;
  final BoutiqueStockCubit cubit;
  final double pageWidth;

  const StockToolbar({
    super.key,
    required this.state,
    required this.cubit,
    required this.pageWidth,
  });

  @override
  State<StockToolbar> createState() => _StockToolbarState();
}

class _StockToolbarState extends State<StockToolbar> {
  late final _search = TextEditingController(text: widget.state.query);

  @override
  void didUpdateWidget(StockToolbar old) {
    super.didUpdateWidget(old);
    // « Tout afficher », ou Précédent dans l'adresse.
    if (widget.state.query != _search.text) _search.text = widget.state.query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = widget.state;
    final cubit = widget.cubit;
    final phone = widget.pageWidth < AppBreakpoints.dataTableCardsMax;
    final field = EteeloSearchField(
      controller: _search,
      hint: l10n.boutiqueStockSearchHint,
      clearLabel: l10n.boutiqueStockSearchClear,
      radius: AppRadius.brMd,
      onChanged: cubit.setQuery,
    );
    final view = ResultsSegmented<bool>(
      value: s.asList,
      options: [
        (false, l10n.boutiqueStockCards),
        (true, l10n.boutiqueStockList),
      ],
      onChanged: cubit.setAsList,
    );
    final chips = [
      if (s.tile case final tile?)
        Tooltip(
          message: l10n.boutiqueStockFilterRemove(_tileLabel(tile, l10n)),
          child: BoutiqueChoiceChip(
            label: '${_tileLabel(tile, l10n)}  ×',
            selected: true,
            fill: AppColors.error,
            onTap: () => cubit.toggleTile(null),
          ),
        ),
      BoutiqueChoiceChip(
        label: l10n.boutiqueStockAllFamilies,
        count: s.familyCount(null),
        selected: s.family == null,
        onTap: () => cubit.setFamily(null),
      ),
      for (final family in ArticleFamily.values)
        BoutiqueChoiceChip(
          label: BoutiqueFamilyStyle.labelOf(family, l10n),
          icon: BoutiqueFamilyStyle.iconOf(family),
          iconColor: BoutiqueFamilyStyle.accentOf(family),
          count: s.familyCount(family),
          selected: s.family == family,
          onTap: () => cubit.setFamily(s.family == family ? null : family),
        ),
    ];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: ResultsPanel.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (phone) ...[
            field,
            const SizedBox(height: AppSpacing.sm),
            Align(alignment: AlignmentDirectional.centerStart, child: view),
          ] else
            Row(
              children: [
                Expanded(child: field),
                const SizedBox(width: AppSpacing.md),
                view,
              ],
            ),
          const SizedBox(height: AppSpacing.md),
          if (phone)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(spacing: AppSpacing.tight, children: chips),
            )
          else
            Wrap(
              spacing: AppSpacing.tight,
              runSpacing: AppSpacing.xs,
              children: chips,
            ),
        ],
      ),
    );
  }

  static String _tileLabel(StockTile tile, AppLocalizations l10n) =>
      switch (tile) {
        StockTile.outOfStock => l10n.boutiqueStockTileOut,
        StockTile.low => l10n.boutiqueStockTileLow,
        StockTile.reserved => l10n.boutiqueStockTileReserved,
        StockTile.watch => l10n.shopDashTileStock,
      };
}
