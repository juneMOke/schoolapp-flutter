import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/article_sheet.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne par taille : reçu, en rayon, réservé, état. Sans réponse du
/// serveur, « reçu » manque et la fiche le dit.
class SheetStock extends StatelessWidget {
  final BoutiqueArticle article;
  final BoutiqueStock stock;
  final ArticleSheet? sheet;
  final bool loading;

  const SheetStock({
    super.key,
    required this.article,
    required this.stock,
    required this.sheet,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sizes = article.sizeScheme.stockKeys;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PopinCardTitle(
            icon: Icons.layers_outlined,
            label: l10n.boutiqueStockSheetStock(article.alertThreshold),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (i, size) in sizes.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.finBillLine),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: _line(context, l10n, size),
            ),
          ],
          if (!loading && sheet == null)
            StockNote(text: l10n.boutiqueStockSheetNoReceived),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, AppLocalizations l10n, String? size) {
    final level = stock.levelOf(article, size);
    final state = level.stateFor(article.alertThreshold);
    final received = sheet?.received[size];
    final style = AppTypography.finance.copyWith(
      color: AppColors.finCollectNextInk,
    );
    final figures = [
      Text(
        '${l10n.boutiqueStockSheetReceived} ${received ?? '—'}',
        style: style,
      ),
      Text('${l10n.boutiqueStockSheetOnHand} ${level.onHand}', style: style),
      Text(
        '${l10n.boutiqueStockSheetReserved} ${level.reserved}',
        style: level.reserved > 0
            ? style.copyWith(
                color: AppColors.gestureWarn,
                fontWeight: FontWeight.w600,
              )
            : style,
      ),
    ];
    final name = size == null
        ? null
        : Text(
            articleSizeText(l10n, size),
            style: style.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          );
    final pill = StockPill(
      label: switch (state) {
        StockState.outOfStock => l10n.boutiqueStockOutSingle,
        StockState.low => l10n.boutiqueStockLowSingle,
        _ => l10n.boutiqueStockAvailableShort(level.available),
      },
      tone: StockPill.toneOf(state),
    );
    // Au téléphone, les chiffres passent sous la taille.
    if (MediaQuery.sizeOf(context).width < AppBreakpoints.dataTableCardsMax) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [name ?? const SizedBox.shrink(), pill],
          ),
          Wrap(spacing: AppSpacing.lg, children: figures),
        ],
      );
    }
    return Row(
      children: [
        if (name != null) Expanded(flex: 3, child: name),
        for (final figure in figures) Expanded(flex: 4, child: figure),
        Expanded(
          flex: 3,
          child: Align(alignment: AlignmentDirectional.centerEnd, child: pill),
        ),
      ],
    );
  }
}
