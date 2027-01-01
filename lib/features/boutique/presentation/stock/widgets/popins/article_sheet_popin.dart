import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_sheet_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/sheet_prices.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/sheet_stock.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que la fiche demande en se fermant.
enum ArticleSheetAction { receive, count, edit }

/// La fiche d'un article (D4) : prix, stock par taille, gestes. Les chiffres
/// de la tablette s'affichent aussitôt ; le reçu et les ventes suivent.
class ArticleSheetPopin extends StatelessWidget {
  final BoutiqueArticle article;
  final StockShelf shelf;
  final AcademicYearContext year;
  final bool online;
  final bool canReceive;
  final bool canCount;
  final bool canManage;

  const ArticleSheetPopin({
    super.key,
    required this.article,
    required this.shelf,
    required this.year,
    required this.online,
    required this.canReceive,
    required this.canCount,
    required this.canManage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final family = BoutiqueFamilyStyle.labelOf(article.family, l10n);
    return BlocBuilder<ArticleSheetCubit, ArticleSheetState>(
      builder: (context, s) {
        final sheet = s.sheet;
        return KubaPopin(
          overtitle: family.isEmpty
              ? l10n.boutiqueStockColArticle
              : l10n.boutiqueStockSheetOvertitle(family),
          title: article.label,
          width: AppDimensions.boutiqueStockSheetPopin,
          head: [
            PopinIntro(
              [
                !article.stockTracked
                    ? l10n.boutiqueStockUntracked
                    : article.sizeScheme.hasSizes
                    ? l10n.boutiqueStockSheetTracked
                    : l10n.boutiqueStockSheetTrackedNoSize,
                if (sheet != null) l10n.boutiqueStockSheetSold(sheet.soldUnits),
                if (!article.active) l10n.boutiqueStockRetired,
              ].join(' · '),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              SheetPrices(article: article, year: year),
              if (!article.stockTracked)
                StockNote(
                  text: BoutiqueStockText.untracked(article.family, l10n),
                )
              else if (!shelf.stock.isOpened(article))
                StockNote(
                  lead: '${l10n.boutiqueStockNeverCounted}.',
                  text: l10n.boutiqueStockNeverCountedNote,
                )
              else
                SheetStock(
                  article: article,
                  stock: shelf.stock,
                  sheet: sheet,
                  loading: s.loading,
                ),
            ],
          ),
          foot: _foot(context, l10n),
        );
      },
    );
  }

  Widget _foot(BuildContext context, AppLocalizations l10n) {
    void leave(ArticleSheetAction action) => Navigator.of(context).pop(action);
    final lead = canManage
        ? KubaButton(
            label: l10n.boutiqueStockEdit,
            icon: Icons.edit_outlined,
            tone: KubaButtonTone.outline,
            onPressed: online ? () => leave(ArticleSheetAction.edit) : null,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: AppDimensions.finFeesMarkerIcon,
                color: AppColors.textMutedAa,
              ),
              const SizedBox(width: AppSpacing.tight),
              Flexible(
                child: Text(
                  l10n.boutiqueStockSheetLocked,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              ),
            ],
          );
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        canManage && !online
            ? Tooltip(message: l10n.boutiqueStockNeedsNetwork, child: lead)
            : lead,
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (canCount)
              KubaButton(
                label: l10n.boutiqueStockCount,
                icon: Icons.checklist_rounded,
                tone: KubaButtonTone.outline,
                onPressed: () => leave(ArticleSheetAction.count),
              ),
            if (canReceive)
              KubaButton(
                label: l10n.boutiqueStockReceive,
                icon: Icons.download_rounded,
                tone: KubaButtonTone.secondary,
                onPressed: () => leave(ArticleSheetAction.receive),
              ),
          ],
        ),
      ],
    );
  }
}
