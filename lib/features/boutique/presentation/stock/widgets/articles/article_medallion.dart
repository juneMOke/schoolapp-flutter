import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';

/// L'icône de la famille dans son carré teinté ; sous la souris, elle pivote
/// de −6° et grossit à 1,06 (M2).
class ArticleMedallion extends StatelessWidget {
  final ArticleFamily? family;
  final bool hovered;

  const ArticleMedallion({
    super.key,
    required this.family,
    this.hovered = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = BoutiqueFamilyStyle.accentOf(family);
    final moved = hovered && !etReduceMotion(context);
    return AnimatedRotation(
      turns: moved ? AppDimensions.boutiqueStockIconTurn : 0,
      duration: etDuration(context, AppMotion.entrance),
      curve: AppMotion.spring,
      child: AnimatedScale(
        scale: moved ? AppDimensions.boutiqueStockIconGrow : 1,
        duration: etDuration(context, AppMotion.entrance),
        curve: AppMotion.spring,
        child: Container(
          width: AppDimensions.boutiqueStockMedallion,
          height: AppDimensions.boutiqueStockMedallion,
          decoration: BoxDecoration(
            color: accent.withValues(
              alpha: AppDimensions.finFeesCycleWashAlpha,
            ),
            borderRadius: AppRadius.brMd,
            border: Border.all(
              color: accent.withValues(
                alpha: AppDimensions.finFeesCycleHeadTint,
              ),
            ),
          ),
          child: Icon(
            BoutiqueFamilyStyle.iconOf(family),
            size: AppDimensions.boutiqueStockGlyph,
            color: accent,
          ),
        ),
      ),
    );
  }
}
