import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/export/csv_writer.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';

enum BoutiqueStockStatus { loading, ready, failure }

enum BoutiqueStockTab {
  articles('articles'),
  prices('prix'),
  movements('mouvements');

  final String key;

  const BoutiqueStockTab(this.key);
}

/// La carte à éclairer après un geste ; [seq] change à chaque geste.
class StockFlash extends Equatable {
  final String articleId;
  final EtTone tone;
  final int seq;

  const StockFlash(this.articleId, this.tone, this.seq);

  @override
  List<Object?> get props => [articleId, tone, seq];
}

class BoutiqueStockState extends Equatable {
  final BoutiqueStockStatus status;
  final Failure? failure;
  final AcademicYearContext? year;
  final StockShelf? shelf;
  final BoutiqueStockTab tab;

  /// Affichage en liste ; en cartes par défaut.
  final bool asList;
  final ArticleFamily? family;
  final StockTile? tile;
  final String query;
  final StockFlash? flash;

  const BoutiqueStockState({
    this.status = BoutiqueStockStatus.loading,
    this.failure,
    this.year,
    this.shelf,
    this.tab = BoutiqueStockTab.articles,
    this.asList = false,
    this.family,
    this.tile,
    this.query = '',
    this.flash,
  });

  bool get isReady => status == BoutiqueStockStatus.ready && shelf != null;

  /// Ce que la tuile laisse : les familles se recomptent dessus.
  List<BoutiqueArticle> get _inTile {
    final shelf = this.shelf;
    if (shelf == null) return const [];
    final tile = this.tile;
    return tile == null
        ? shelf.articles
        : [
            for (final a in shelf.articles)
              if (shelf.tileCount(a, tile) > 0) a,
          ];
  }

  int familyCount(ArticleFamily? family) => family == null
      ? _inTile.length
      : _inTile.where((a) => a.family == family).length;

  List<BoutiqueArticle> get visible {
    final words = _fold(query).split(' ').where((w) => w.isNotEmpty);
    return [
      for (final a in _inTile)
        if (family == null || a.family == family)
          if (words.every(_fold('${a.label} ${a.code}').contains)) a,
    ];
  }

  static String _fold(String text) =>
      CsvWriter.removeDiacritics(text.toLowerCase());

  BoutiqueStockState copyWith({
    BoutiqueStockStatus? status,
    Failure? failure,
    AcademicYearContext? year,
    StockShelf? Function()? shelf,
    BoutiqueStockTab? tab,
    bool? asList,
    ArticleFamily? Function()? family,
    StockTile? Function()? tile,
    String? query,
    StockFlash? flash,
  }) => BoutiqueStockState(
    status: status ?? this.status,
    failure: failure ?? this.failure,
    year: year ?? this.year,
    shelf: shelf == null ? this.shelf : shelf(),
    tab: tab ?? this.tab,
    asList: asList ?? this.asList,
    family: family == null ? this.family : family(),
    tile: tile == null ? this.tile : tile(),
    query: query ?? this.query,
    flash: flash ?? this.flash,
  );

  @override
  List<Object?> get props => [
    status,
    failure,
    year,
    shelf,
    tab,
    asList,
    family,
    tile,
    query,
    flash,
  ];
}
