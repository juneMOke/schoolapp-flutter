import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_identity.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_medallion.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_row_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/stock_flash_box.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne de l'affichage Liste (D3). [stacked] : au téléphone, tout
/// s'empile (Q10).
class ArticleRow extends StatelessWidget {
  final BoutiqueArticle article;
  final StockShelf shelf;
  final BoutiqueStockGestures gestures;
  final StockFlash? flash;
  final bool stacked;

  const ArticleRow({
    super.key,
    required this.article,
    required this.shelf,
    required this.gestures,
    required this.flash,
    required this.stacked,
  });

  /// Les parts des colonnes, partagées avec l'en-tête.
  static const flexes = (article: 30, price: 20, sizes: 34, available: 18);

  static double actionsWidth(BuildContext context) =>
      3 * pointerTarget(context, AppDimensions.rowEyeSquare) +
      2 * AppSpacing.xs;

  @override
  Widget build(BuildContext context) => StockFlashBox(
    articleId: article.id,
    flash: flash,
    child: Material(
      color: AppColors.surfaceRaised.withValues(alpha: 0),
      child: InkWell(
        onTap: () => gestures.open(article),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: BoutiqueFamilyStyle.accentOf(article.family),
                width: AppDimensions.finFeesMarkerFilet,
              ),
            ),
          ),
          child: stacked ? _stacked(context) : _columns(context),
        ),
      ),
    ),
  );

  Widget _columns(BuildContext context) => Row(
    children: [
      Expanded(flex: flexes.article, child: _identity()),
      Expanded(
        flex: flexes.price,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            BoutiqueStockText.price(article, AppLocalizations.of(context)!),
            style: AppTypography.finance.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      Expanded(flex: flexes.sizes, child: _sizes(context)),
      Expanded(
        flex: flexes.available,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: _available(context),
          ),
        ),
      ),
      SizedBox(width: actionsWidth(context), child: _actions(context)),
    ],
  );

  Widget _stacked(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _identity()),
          const SizedBox(width: AppSpacing.sm),
          _available(context),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      ArticlePrice(article: article),
      const SizedBox(height: AppSpacing.sm),
      _sizes(context),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: _actions(context),
      ),
    ],
  );

  Widget _identity() => Row(
    children: [
      ArticleMedallion(family: article.family),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: ArticleIdentity(article: article, showPrice: false)),
      const SizedBox(width: AppSpacing.sm),
    ],
  );

  Widget _sizes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    if (!article.stockTracked) {
      return Text(l10n.boutiqueStockUntracked, style: muted);
    }
    if (!shelf.stock.isOpened(article)) {
      return Text(l10n.boutiqueStockNeverCounted, style: muted);
    }
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final size in article.sizeScheme.stockKeys)
          ArticleSizeTag(
            size: size,
            level: shelf.stock.levelOf(article, size),
            threshold: article.alertThreshold,
          ),
      ],
    );
  }

  Widget _available(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.titleMedium.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.textMutedAa,
    );
    if (!article.stockTracked || !shelf.stock.isOpened(article)) {
      return Text('—', style: style);
    }
    final reserved = shelf.stock.reservedOf(article);
    final state = shelf.stock.countOf(article, StockState.outOfStock) > 0
        ? StockState.outOfStock
        : shelf.stock.countOf(article, StockState.low) > 0
        ? StockState.low
        : StockState.available;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${shelf.stock.availableOf(article)}',
          style: style.copyWith(
            color: state == StockState.available
                ? AppColors.financeInk
                : StockPill.toneOf(state).strong,
          ),
        ),
        if (reserved > 0)
          Text(
            l10n.boutiqueStockReserved(reserved),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.gestureWarn,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _actions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final receive = gestures.receiveOf(article);
    final count = gestures.countOf(
      article,
      needsOpening: shelf.needsOpening(article),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (receive != null)
          ArticleRowAction(
            icon: Icons.download_rounded,
            tooltip: l10n.boutiqueStockReceiveOf(article.label),
            onPressed: receive,
          ),
        if (count != null)
          ArticleRowAction(
            icon: Icons.checklist_rounded,
            tooltip: l10n.boutiqueStockCountOf(article.label),
            onPressed: count,
          ),
        EteeloRowEyeButton(
          tooltip: l10n.boutiqueStockOpenSheet(article.label),
          rowIsTarget: true,
          onPressed: () => gestures.open(article),
        ),
      ],
    );
  }
}
