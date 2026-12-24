import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le nom d'un article, sa famille dans sa couleur, et [showPrice] : son prix.
class ArticleIdentity extends StatelessWidget {
  final BoutiqueArticle article;
  final bool showPrice;

  const ArticleIdentity({
    super.key,
    required this.article,
    this.showPrice = true,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final family = BoutiqueFamilyStyle.labelOf(article.family, l10n);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          article.label,
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppDimensions.finFeesPillPadV),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (family.isNotEmpty)
              Text(
                family,
                style: AppTypography.labelMedium.copyWith(
                  color: BoutiqueFamilyStyle.accentOf(article.family),
                  fontWeight: FontWeight.w600,
                ),
              ),
            // À plat : la mention du niveau passe seule à la ligne.
            if (showPrice) ...ArticlePrice.pieces(article, l10n),
            if (!article.active)
              StockPill(
                label: l10n.boutiqueStockRetired,
                icon: Icons.visibility_off_outlined,
                tone: EtTone.neutral,
              ),
          ],
        ),
      ],
    );
  }
}

/// « 10 $ – 15 $ » dans sa pastille, et « selon le niveau ».
class ArticlePrice extends StatelessWidget {
  final BoutiqueArticle article;

  const ArticlePrice({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: pieces(article, AppLocalizations.of(context)!),
    );
  }

  static List<Widget> pieces(
    BoutiqueArticle article,
    AppLocalizations l10n,
  ) => [
    Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppDimensions.finFeesPillPadV / 2,
      ),
      decoration: const BoxDecoration(
        color: AppColors.finCollectSwitch,
        borderRadius: AppRadius.brPill,
      ),
      child: Text(
        BoutiqueStockText.price(article, l10n),
        style: AppTypography.labelMedium.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    if (BoutiqueStockText.variesByLevel(article))
      Text(
        l10n.boutiqueStockPerLevel,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
      ),
  ];
}
