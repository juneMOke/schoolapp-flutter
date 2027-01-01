import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_card.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_list.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_row.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/stock_toolbar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Articles et stock : recherche et filtres, puis les cartes (350 dp
/// au moins, autant par rangée que la place le permet) ou la liste.
class ArticlesView extends StatelessWidget {
  final BoutiqueStockState state;
  final StockShelf shelf;
  final BoutiqueStockCubit cubit;
  final BoutiqueStockGestures gestures;
  final double pageWidth;

  const ArticlesView({
    super.key,
    required this.state,
    required this.shelf,
    required this.cubit,
    required this.gestures,
    required this.pageWidth,
  });

  @override
  Widget build(BuildContext context) {
    final articles = state.visible;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StockToolbar(state: state, cubit: cubit, pageWidth: pageWidth),
        const SizedBox(height: AppSpacing.lg),
        // Changer de filtre ou d'affichage rejoue la cascade (M1) ; taper
        // dans la recherche, non.
        KeyedSubtree(
          key: ValueKey((state.asList, state.family, state.tile)),
          child: articles.isEmpty
              ? _nothing(context)
              : state.asList
              ? _list(articles)
              : _cards(articles),
        ),
      ],
    );
  }

  Widget _rise(int i, BoutiqueArticle a, Widget child) => EtRiseIn(
    key: ValueKey(a.id),
    delay: etCascadeDelay(i),
    duration: AppMotion.listCascade,
    offset: const Offset(0, AppSpacing.lg),
    child: child,
  );

  Widget _list(List<BoutiqueArticle> articles) => ArticleList(
    pageWidth: pageWidth,
    rows: (stacked) => [
      for (final (i, a) in articles.indexed)
        _rise(
          i,
          a,
          ArticleRow(
            article: a,
            shelf: shelf,
            gestures: gestures,
            flash: state.flash,
            stacked: stacked,
          ),
        ),
    ],
  );

  Widget _cards(List<BoutiqueArticle> articles) {
    const gap = AppSpacing.lg;
    final perRow = math.max(
      1,
      ((pageWidth + gap) / (AppDimensions.boutiqueStockCardMin + gap)).floor(),
    );
    Widget card(int i) => i >= articles.length
        ? const SizedBox.shrink()
        : _rise(
            i,
            articles[i],
            ArticleCard(
              article: articles[i],
              shelf: shelf,
              gestures: gestures,
              flash: state.flash,
            ),
          );
    return Column(
      spacing: gap,
      children: [
        for (var i = 0; i < articles.length; i += perRow)
          EqualHeightRow(
            flexes: List.filled(perRow, 1),
            gap: gap,
            children: [for (var j = i; j < i + perRow; j++) card(j)],
          ),
      ],
    );
  }

  Widget _nothing(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Une recherche sans réponse n'est pas une bonne nouvelle ; une tuile
    // vide, si.
    final searched = state.query.trim().isNotEmpty || state.tile == null;
    return EteeloEmptyResult(
      label: searched
          ? l10n.boutiqueStockNoMatchTitle
          : l10n.boutiqueStockNothingTitle,
      description: searched
          ? l10n.boutiqueStockNoMatchMessage
          : l10n.boutiqueStockNothingMessage,
      medallionIcon: searched ? Icons.search_rounded : Icons.check_rounded,
      fullWidthCard: true,
      primaryAction: EteeloButton.outline(
        label: l10n.boutiqueStockShowAll,
        icon: Icons.filter_alt_off_outlined,
        fullWidth: false,
        onPressed: cubit.showAll,
      ),
    );
  }
}
