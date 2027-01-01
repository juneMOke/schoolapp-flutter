import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dashboard.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_gauge_row.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc E : les cinq articles les plus vendus, en quantité.
class ShopTopPanel extends StatelessWidget {
  final List<ShopTopArticle> articles;
  final ValueChanged<String> onArticle;

  const ShopTopPanel({
    super.key,
    required this.articles,
    required this.onArticle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final top = articles.fold(0, (m, a) => a.quantity > m ? a.quantity : m);
    return ResultsPanel(
      icon: Icons.workspace_premium_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.shopDashTop,
      subtitle: l10n.shopDashTopSub,
      child: articles.isEmpty
          ? Text(
              l10n.shopDashNoSale,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, a) in articles.indexed)
                  ShopGaugeRow(
                    lead: _Rank(i + 1),
                    label: a.label,
                    quantity: a.quantity,
                    percent: top == 0 ? 0 : a.quantity * 100 / top,
                    color: BoutiqueFamilyStyle.accentOf(a.family),
                    onTap: () => onArticle(a.articleId),
                  ),
              ],
            ),
    );
  }
}

/// Le rang, dans un rond ; le premier est doré.
class _Rank extends StatelessWidget {
  final int rank;

  const _Rank(this.rank);

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.shopDashRank,
    height: AppDimensions.shopDashRank,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: rank == 1
          ? AppColors.finDashPointOcreSoft
          : AppColors.finDashUsdWash,
    ),
    child: Text(
      '$rank',
      textScaler: TextScaler.noScaling,
      style: AppTypography.labelSmall.copyWith(
        color: rank == 1 ? AppColors.boutiqueActesOchre : AppColors.bleuArdoise,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
