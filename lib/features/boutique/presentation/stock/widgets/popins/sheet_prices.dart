import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le prix unique, ou une tuile par niveau.
class SheetPrices extends StatelessWidget {
  final BoutiqueArticle article;
  final AcademicYearContext year;

  const SheetPrices({super.key, required this.article, required this.year});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final perLevel = article.pricingMode == PricingMode.prixParNiveau;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              PopinCardTitle(
                icon: Icons.sell_outlined,
                label: perLevel
                    ? l10n.boutiqueStockSheetPrices
                    : l10n.boutiqueStockSheetPrice,
              ),
              if (article.sizeScheme.hasSizes)
                Text(
                  l10n.boutiqueStockSheetPriceNote,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (!perLevel)
            Text(
              BoutiqueStockText.price(article, l10n),
              style: AppTypography.titleLarge.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final bundle in year.schoolLevelGroups)
                  for (final level in bundle.levels)
                    Container(
                      width: AppDimensions.boutiqueStockLevelTile * scale,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.finFeesMarkerGap,
                        vertical: AppSpacing.tight,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.finCollectNextWash,
                        borderRadius: AppRadius.brSm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level.name,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            switch (article.levelPrices[level.id]) {
                              final cents? => BoutiqueMoneyFormat.compact(
                                cents,
                                article.currency,
                              ),
                              null => '—',
                            },
                            style: AppTypography.titleMedium.copyWith(
                              color: AppColors.financeInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
        ],
      ),
    );
  }
}
