import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/grid/equal_height_row.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_gestures.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_identity.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_medallion.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/size_cell.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/stock_flash_box.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte d'un article (D2) : filet de sa famille, disponible, pastilles,
/// tailles, gestes. La toucher ouvre sa fiche.
class ArticleCard extends StatelessWidget {
  final BoutiqueArticle article;
  final StockShelf shelf;
  final BoutiqueStockGestures gestures;
  final StockFlash? flash;

  const ArticleCard({
    super.key,
    required this.article,
    required this.shelf,
    required this.gestures,
    required this.flash,
  });

  static const _radius = AppRadius.brCard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EtHoverLift(
      borderRadius: _radius,
      builder: (context, hovered) => EtPressable(
        onTap: () => gestures.open(article),
        borderRadius: _radius,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceRaised,
            borderRadius: _radius,
            border: Border.all(color: AppColors.finBillCardBorder),
          ),
          child: StockFlashBox(
            articleId: article.id,
            flash: flash,
            child: Stack(
              fit: StackFit.passthrough,
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: AppDimensions.boutiqueStockCardFilet,
                  child: ColoredBox(
                    color: BoutiqueFamilyStyle.accentOf(article.family),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sectionGap,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.gridGap,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _head(l10n, hovered),
                      const SizedBox(height: AppSpacing.md),
                      ..._stock(l10n),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool hovered) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ArticleMedallion(family: article.family, hovered: hovered),
      const SizedBox(width: AppSpacing.md),
      Expanded(child: ArticleIdentity(article: article)),
      const SizedBox(width: AppSpacing.sm),
      EteeloRowEyeButton(
        tooltip: l10n.boutiqueStockOpenSheet(article.label),
        hovered: hovered,
        onPressed: () => gestures.open(article),
      ),
    ],
  );

  List<Widget> _stock(AppLocalizations l10n) {
    if (!article.stockTracked) {
      return [
        StockNote(text: BoutiqueStockText.untracked(article.family, l10n)),
      ];
    }
    final opened = shelf.stock.isOpened(article);
    final sizes = article.sizeScheme.stockKeys;
    final receive = gestures.receiveOf(article);
    final count = gestures.countOf(
      article,
      needsOpening: shelf.needsOpening(article),
    );
    return [
      if (!opened)
        StockNote(
          lead: '${l10n.boutiqueStockNeverCounted}.',
          text: l10n.boutiqueStockNeverCountedNote,
        )
      else ...[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            _available(l10n),
            Wrap(
              spacing: AppSpacing.tight,
              runSpacing: AppSpacing.xs,
              children: stockPillsOf(article, shelf, l10n),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        EqualHeightRow(
          flexes: List.filled(sizes.length, 1),
          gap: AppSpacing.tight,
          children: [
            for (final size in sizes)
              SizeCell(
                article: article,
                size: size,
                level: shelf.stock.levelOf(article, size),
              ),
          ],
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              if (receive != null)
                KubaButton(
                  label: l10n.boutiqueStockReceive,
                  icon: Icons.download_rounded,
                  tone: KubaButtonTone.outline,
                  height: AppDimensions.boutiqueStockButton,
                  dense: true,
                  onPressed: receive,
                ),
              if (count != null)
                KubaButton(
                  label: l10n.boutiqueStockCount,
                  icon: Icons.checklist_rounded,
                  tone: KubaButtonTone.outline,
                  height: AppDimensions.boutiqueStockButton,
                  dense: true,
                  onPressed: count,
                ),
            ],
          ),
          Text(
            l10n.boutiqueStockAlertUnder(article.alertThreshold),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    ];
  }

  Widget _available(AppLocalizations l10n) {
    final n = shelf.stock.availableOf(article);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$n',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: ' ${l10n.boutiqueStockAvailableWord(n)}'),
        ],
      ),
      style: AppTypography.finance.copyWith(color: AppColors.textSecondary),
    );
  }
}
