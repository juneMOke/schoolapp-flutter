import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/articles/article_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'affichage Liste : un tableau dès 600 reçus, des lignes empilées en
/// dessous (Q10).
class ArticleList extends StatelessWidget {
  final double pageWidth;

  /// Les lignes, déjà montées par l'appelant (cascade).
  final List<Widget> Function(bool stacked) rows;

  const ArticleList({super.key, required this.pageWidth, required this.rows});

  @override
  Widget build(BuildContext context) {
    final stacked = pageWidth < AppBreakpoints.dataTableCardsMax;
    final lines = rows(stacked);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: ResultsPanel.decoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!stacked) _head(context),
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.finBillLine),
            line,
          ],
        ],
      ),
    );
  }

  Widget _head(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget cell(int flex, String label, {bool end = false}) => Expanded(
      flex: flex,
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: end ? AppSpacing.lg : 0),
        child: Text(
          label.toUpperCase(),
          textAlign: end ? TextAlign.end : TextAlign.start,
          style: AppTypography.labelCaps.copyWith(
            color: AppColors.terreCuiteInk,
          ),
        ),
      ),
    );
    const f = ArticleRow.flexes;
    return Container(
      color: AppColors.terreCuiteSoft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          cell(f.article, l10n.boutiqueStockColArticle),
          cell(f.price, l10n.boutiqueStockColPrice),
          cell(f.sizes, l10n.boutiqueStockColSizes),
          cell(f.available, l10n.boutiqueStockColAvailable, end: true),
          SizedBox(
            width: ArticleRow.actionsWidth(context),
            child: Text(
              l10n.boutiqueStockColActions.toUpperCase(),
              textAlign: TextAlign.end,
              style: AppTypography.labelCaps.copyWith(
                color: AppColors.terreCuiteInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
