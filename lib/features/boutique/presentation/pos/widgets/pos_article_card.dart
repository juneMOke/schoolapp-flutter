import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_stock.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un article du catalogue : barre de sa famille, prix, état du stock et
/// quantité déjà au panier.
class PosArticleCard extends StatelessWidget {
  final BoutiqueArticle article;
  final BoutiqueStock stock;
  final int inCart;
  final VoidCallback onTap;

  const PosArticleCard({
    super.key,
    required this.article,
    required this.stock,
    required this.inCart,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = BoutiqueFamilyStyle.accentOf(article.family);
    final (stockLabel, tone) = PosText.stock(article, stock, l10n);
    final picked = inCart > 0;
    return EtHoverLift(
      borderRadius: AppRadius.brCard,
      builder: (context, hovered) => EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brCard,
        semanticLabel: [
          article.label,
          PosText.priceRange(article),
          if (article.requiresLevel) l10n.boutiquePosByLevel,
          stockLabel,
          if (picked) l10n.boutiquePosInCart(inCart),
        ].join(', '),
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.medium),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: picked
                ? Color.alphaBlend(
                    accent.withValues(alpha: AppDimensions.boutiquePosCardTint),
                    AppColors.surfaceRaised,
                  )
                : AppColors.surfaceRaised,
            borderRadius: AppRadius.brCard,
            border: Border.all(
              color: picked || hovered ? accent : AppColors.border,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: AppDimensions.boutiquePosCardBar,
                child: ColoredBox(color: accent),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _content(l10n, accent, stockLabel, tone),
              ),
              if (picked)
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: EtBump(
                    trigger: inCart,
                    child: _CountBadge(count: inCart, color: accent),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _content(
    AppLocalizations l10n,
    Color accent,
    String stockLabel,
    EtTone tone,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: AppDimensions.boutiquePosCardIconBox,
        height: AppDimensions.boutiquePosCardIconBox,
        decoration: BoxDecoration(
          color: accent.withValues(
            alpha: AppDimensions.boutiquePosCardIconTint,
          ),
          borderRadius: AppRadius.brMd,
        ),
        child: Icon(
          BoutiqueFamilyStyle.iconOf(article.family),
          size: AppDimensions.boutiquePosCardIcon,
          color: accent,
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        article.label,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text.rich(
        TextSpan(
          text: PosText.priceRange(article),
          style: AppTypography.bodyMedium.copyWith(
            color: accent,
            fontWeight: FontWeight.w700,
          ),
          children: [
            if (article.requiresLevel)
              TextSpan(
                text: ' ${l10n.boutiquePosByLevel}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      DecoratedBox(
        decoration: BoxDecoration(
          color: tone.soft,
          borderRadius: AppRadius.brPill,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(
            stockLabel,
            style: AppTextStyles.badge.copyWith(color: tone.strong),
          ),
        ),
      ),
    ],
  );
}

class _CountBadge extends StatelessWidget {
  final int count;
  final Color color;

  const _CountBadge({required this.count, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(
      minWidth: AppDimensions.boutiquePosCountBadge,
      minHeight: AppDimensions.boutiquePosCountBadge,
    ),
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    decoration: BoxDecoration(color: color, borderRadius: AppRadius.brPill),
    child: Text(
      '$count',
      style: AppTextStyles.badge.copyWith(color: AppColors.textOnDark),
    ),
  );
}
