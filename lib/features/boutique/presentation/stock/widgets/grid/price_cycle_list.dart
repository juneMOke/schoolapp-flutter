import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group_bundle.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/grid/price_cycle_table.dart';

/// La grille au téléphone : niveau par niveau, un article par ligne, sans
/// défilement de côté (Q10).
class PriceCycleList extends StatelessWidget {
  final SchoolLevelGroupBundle cycle;
  final List<BoutiqueArticle> articles;
  final PriceCellBuilder cell;

  const PriceCycleList({
    super.key,
    required this.cycle,
    required this.articles,
    required this.cell,
  });

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final level in cycle.levels) ...[
          Container(
            color: AppColors.finFeesTableHead,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              level.name,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.insOcre,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          for (final a in articles)
            Container(
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(
                    color: BoutiqueFamilyStyle.accentOf(a.family),
                    width: AppDimensions.finFeesMarkerFilet,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      a.label,
                      style: AppTypography.finance.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: AppDimensions.boutiqueStockGridField * scale,
                    child: cell(a, level.id, level.name),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
