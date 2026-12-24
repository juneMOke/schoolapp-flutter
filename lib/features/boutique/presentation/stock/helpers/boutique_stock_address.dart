import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';

/// Ce que l'adresse retient (Q2) : l'onglet, l'affichage, la famille, la
/// tuile et la recherche.
abstract final class BoutiqueStockAddress {
  static const tab = 'onglet';
  static const view = 'affichage';
  static const family = 'famille';
  static const tile = 'filtre';
  static const query = 'recherche';
  static const _list = 'liste';

  /// Chaque lettre tapée ne doit pas devenir une page de l'historique.
  static const quietKeys = {query};

  static Map<String, String?> toParams(BoutiqueStockState s) => {
    tab: s.tab == BoutiqueStockTab.articles ? null : s.tab.key,
    view: s.asList ? _list : null,
    family: s.family?.wire.toLowerCase(),
    tile: s.tile?.key,
    query: s.query.trim().isEmpty ? null : s.query,
  };

  static void apply(BoutiqueStockCubit cubit, Map<String, String?> v) =>
      cubit.applyAddress(
        tab: BoutiqueStockTab.values.firstWhere(
          (t) => t.key == v[tab],
          orElse: () => BoutiqueStockTab.articles,
        ),
        asList: v[view] == _list,
        family: _familyOf(v[family]),
        tile: StockTile.fromKey(v[tile]),
        query: v[query] ?? '',
      );

  static ArticleFamily? _familyOf(String? raw) {
    for (final f in ArticleFamily.values) {
      if (f.wire.toLowerCase() == raw) return f;
    }
    return null;
  }
}
