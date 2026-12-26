import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/banner/boutique_stock_tile.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre tuiles (R4) : une rangée dès 820 reçus par la page (Q7), deux
/// par ligne en dessous.
class BoutiqueStockTiles extends StatelessWidget {
  final StockShelf shelf;
  final StockTile? selected;
  final double pageWidth;

  /// `null` : la première tuile, qui montre tout.
  final ValueChanged<StockTile?> onTile;

  const BoutiqueStockTiles({
    super.key,
    required this.shelf,
    required this.selected,
    required this.pageWidth,
    required this.onTile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    BoutiqueStockTile tile(
      StockTile kind,
      IconData icon,
      Color tone,
      String label,
      String detail,
    ) => BoutiqueStockTile(
      icon: icon,
      tone: tone,
      label: label,
      value: shelf.countOf(kind),
      detail: detail,
      selected: selected == kind,
      onTap: () => onTile(kind),
    );
    final tiles = <Widget>[
      BoutiqueStockTile(
        icon: Icons.layers_outlined,
        tone: AppColors.finFeesMarkerTotal,
        label: l10n.boutiqueStockTileAvailable,
        value: shelf.available,
        detail: l10n.boutiqueStockTileAvailableDetail(
          shelf.tracked,
          shelf.untracked,
        ),
        selected: selected == null,
        onTap: () => onTile(null),
      ),
      tile(
        StockTile.outOfStock,
        Icons.warning_amber_rounded,
        AppColors.finFeesMarkerDue,
        l10n.boutiqueStockTileOut,
        l10n.boutiqueStockTileOutDetail,
      ),
      tile(
        StockTile.low,
        Icons.schedule_rounded,
        AppColors.finFeesMarkerNext,
        l10n.boutiqueStockTileLow,
        l10n.boutiqueStockTileLowDetail,
      ),
      tile(
        StockTile.reserved,
        Icons.back_hand_outlined,
        AppColors.finFeesMarkerEnrollment,
        l10n.boutiqueStockTileReserved,
        l10n.boutiqueStockTileReservedDetail,
      ),
    ];
    final perRow = pageWidth >= AppBreakpoints.searchUnfoldMin ? 4 : 2;
    return Column(
      children: [
        for (var i = 0; i < tiles.length; i += perRow) ...[
          if (i > 0) const SizedBox(height: AppSpacing.md),
          EqualHeightRow(
            flexes: List.filled(perRow, 1),
            gap: AppSpacing.md,
            children: tiles.sublist(i, i + perRow),
          ),
        ],
      ],
    );
  }
}
