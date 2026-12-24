part of 'pos_cubit.dart';

enum PosStatus { loading, ready, failure }

/// La vente qui vient d'être écrite, telle que « Vente encaissée » la montre.
class PosDone extends Equatable {
  final RecordedSale sale;
  final Money paid;
  final int changeCents;
  final int laterCount;

  const PosDone({
    required this.sale,
    required this.paid,
    required this.changeCents,
    required this.laterCount,
  });

  @override
  List<Object?> get props => [sale, paid, changeCents, laterCount];
}

class PosState extends Equatable {
  final PosStatus status;
  final BoutiqueCatalog catalog;
  final BoutiqueStock stock;
  final BoutiqueCart cart;

  /// Le taux en vigueur ; `null` : les francs sont bloqués.
  final ExchangeRate? rate;
  final String query;
  final ArticleFamily? family;
  final Failure? failure;

  /// Le payeur reconnu au répertoire pour le numéro saisi.
  final BoutiquePayer? payerMatch;
  final bool collecting;
  final Failure? saleFailure;
  final PosDone? done;

  /// Les lignes touchées par le dernier ajout, et combien d'ajouts : la ligne
  /// s'éclaire à chacun.
  final Set<String> freshLines;
  final int additions;

  /// Les lignes retirées qui finissent de sortir : encaisser attend.
  final Set<String> leaving;

  const PosState({
    this.status = PosStatus.loading,
    this.catalog = const BoutiqueCatalog(articles: [], withheld: false),
    this.stock = const BoutiqueStock(),
    this.cart = const BoutiqueCart(),
    this.rate,
    this.query = '',
    this.family,
    this.failure,
    this.payerMatch,
    this.collecting = false,
    this.saleFailure,
    this.done,
    this.freshLines = const {},
    this.additions = 0,
    this.leaving = const {},
  });

  CartCheckout get checkout => CartCheckout.of(cart, usdToCdf: rate);

  CartDelivery get delivery => CartDelivery.of(cart, stock);

  /// Les articles vendables, par famille puis par nom ; une famille inconnue
  /// de cette version se range à la fin.
  List<BoutiqueArticle> get sellable =>
      [
        for (final article in catalog.articles)
          if (article.isSellable) article,
      ]..sort((a, b) {
        int rank(BoutiqueArticle x) =>
            x.family?.index ?? ArticleFamily.values.length;
        final byFamily = rank(a).compareTo(rank(b));
        return byFamily != 0 ? byFamily : a.label.compareTo(b.label);
      });

  /// Filtrés par famille et par recherche (libellé, code), accents repliés.
  List<BoutiqueArticle> get visible => [
    for (final article in sellable)
      if ((family == null || article.family == family) &&
          (SearchNormalizationHelper.contains(article.label, query) ||
              SearchNormalizationHelper.contains(article.code, query)))
        article,
  ];

  /// Le taux et les valeurs nulles se posent par fonction : `null` y est une
  /// valeur, pas un oubli.
  PosState copyWith({
    PosStatus? status,
    BoutiqueCatalog? catalog,
    BoutiqueStock? stock,
    BoutiqueCart? cart,
    ExchangeRate? Function()? rate,
    String? query,
    ArticleFamily? Function()? family,
    Failure? Function()? failure,
    BoutiquePayer? Function()? payerMatch,
    bool? collecting,
    Failure? Function()? saleFailure,
    PosDone? Function()? done,
    Set<String>? freshLines,
    int? additions,
    Set<String>? leaving,
  }) => PosState(
    status: status ?? this.status,
    catalog: catalog ?? this.catalog,
    stock: stock ?? this.stock,
    cart: cart ?? this.cart,
    rate: rate == null ? this.rate : rate(),
    query: query ?? this.query,
    family: family == null ? this.family : family(),
    failure: failure == null ? this.failure : failure(),
    payerMatch: payerMatch == null ? this.payerMatch : payerMatch(),
    collecting: collecting ?? this.collecting,
    saleFailure: saleFailure == null ? this.saleFailure : saleFailure(),
    done: done == null ? this.done : done(),
    freshLines: freshLines ?? this.freshLines,
    additions: additions ?? this.additions,
    leaving: leaving ?? this.leaving,
  );

  @override
  List<Object?> get props => [
    status,
    catalog,
    stock,
    cart,
    rate,
    query,
    family,
    failure,
    payerMatch,
    collecting,
    saleFailure,
    done,
    freshLines,
    additions,
    leaving,
  ];
}
