import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_article_card.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/widgets/pos_card_grid.dart';
import 'package:school_app_flutter/features/boutique/presentation/widgets/states/boutique_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B : la recherche, les familles et les cartes, avec leurs états.
class PosCatalog extends StatelessWidget {
  static const int _skeletonCards = 6;

  final PosState state;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final ValueChanged<String> onSearch;
  final ValueChanged<ArticleFamily?> onFamily;
  final ValueChanged<BoutiqueArticle> onArticle;
  final VoidCallback onRetry;
  final VoidCallback onReconnect;

  const PosCatalog({
    super.key,
    required this.state,
    required this.searchController,
    required this.searchFocus,
    required this.onSearch,
    required this.onFamily,
    required this.onArticle,
    required this.onRetry,
    required this.onReconnect,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EteeloSearchField(
          controller: searchController,
          focusNode: searchFocus,
          hint: l10n.boutiquePosSearch,
          clearLabel: l10n.boutiquePosSearchClear,
          onChanged: onSearch,
        ),
        const SizedBox(height: AppSpacing.md),
        _families(l10n),
        const SizedBox(height: AppSpacing.md),
        AnimatedSwitcher(
          duration: etDuration(context, AppMotion.medium),
          // Calé en haut : une liste plus courte ne se recentre pas.
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          child: KeyedSubtree(
            key: ValueKey((state.status, state.family)),
            child: _results(l10n),
          ),
        ),
      ],
    );
  }

  Widget _families(AppLocalizations l10n) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final family in <ArticleFamily?>[null, ...ArticleFamily.values])
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
            child: EteeloFilterChip(
              label: family == null
                  ? l10n.boutiquePosAll
                  : BoutiqueFamilyStyle.labelOf(family, l10n),
              icon: family == null ? null : BoutiqueFamilyStyle.iconOf(family),
              selected: state.family == family,
              color: AppColors.bleuArdoise,
              soft: AppColors.bleuArdoise,
              ink: AppColors.textOnDark,
              padTapTarget: true,
              onTap: () => onFamily(family),
            ),
          ),
      ],
    ),
  );

  Widget _results(AppLocalizations l10n) {
    final failure = state.failure;
    if (state.status == PosStatus.failure && failure != null) {
      return BoutiqueResultsErrorState(
        failure: failure,
        onRetry: onRetry,
        onReconnect: onReconnect,
      );
    }
    if (state.status != PosStatus.ready) {
      return PosCardGrid(
        cards: [
          for (var i = 0; i < _skeletonCards; i++)
            const EteeloSkeletonBox(
              height: AppDimensions.boutiquePosCardSkeleton,
              borderRadius: AppRadius.brCard,
            ),
        ],
      );
    }
    final articles = state.visible;
    if (articles.isEmpty) return _empty(l10n);
    return PosCardGrid(
      cards: [
        for (final article in articles)
          PosArticleCard(
            key: ValueKey(article.id),
            article: article,
            stock: state.stock,
            inCart: state.cart.quantityOfArticle(article.id),
            onTap: () => onArticle(article),
          ),
      ],
    );
  }

  /// Catalogue retenu, catalogue vide, ou recherche sans résultat : trois
  /// causes, trois phrases.
  Widget _empty(AppLocalizations l10n) {
    final (title, message) = state.catalog.withheld
        ? (
            l10n.boutiqueWithheldCatalogTitle,
            l10n.boutiqueWithheldCatalogMessage,
          )
        : state.sellable.isEmpty
        ? (l10n.boutiqueEmptyCatalogTitle, l10n.boutiqueEmptyCatalogMessage)
        : (l10n.boutiquePosNoMatchTitle, l10n.boutiquePosNoMatch);
    return EteeloEmptyResult(
      label: title,
      description: message,
      fullWidthCard: true,
    );
  }
}
