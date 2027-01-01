import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/article_family.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_gauge_row.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_family_style.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc D : les articles vendus, famille par famille. La jauge compare à la
/// famille la plus vendue, le pourcentage au total.
class ShopFamiliesPanel extends StatelessWidget {
  final List<({ArticleFamily family, int quantity})> families;
  final ValueChanged<ArticleFamily> onFamily;

  const ShopFamiliesPanel({
    super.key,
    required this.families,
    required this.onFamily,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = families.fold(0, (sum, f) => sum + f.quantity);
    final top = families.fold(0, (m, f) => f.quantity > m ? f.quantity : m);
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.finDashUsdWash,
      title: l10n.shopDashFamilies,
      subtitle: l10n.shopDashFamiliesSub,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final f in families)
            ShopGaugeRow(
              lead: ShopFamilyBadge(family: f.family),
              label: BoutiqueFamilyStyle.labelOf(f.family, l10n),
              hint: l10n.shopDashShare(
                total == 0 ? 0 : (f.quantity * 100 / total).round(),
              ),
              quantity: f.quantity,
              percent: top == 0 ? 0 : f.quantity * 100 / top,
              color: BoutiqueFamilyStyle.accentOf(f.family),
              onTap: () => onFamily(f.family),
            ),
        ],
      ),
    );
  }
}

/// L'icône d'une famille sur son fond teinté.
class ShopFamilyBadge extends StatelessWidget {
  final ArticleFamily? family;
  final double size;

  const ShopFamilyBadge({
    super.key,
    required this.family,
    this.size = AppDimensions.shopDashFamilyBadge,
  });

  @override
  Widget build(BuildContext context) {
    final accent = BoutiqueFamilyStyle.accentOf(family);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: AppDimensions.boutiquePosCardIconTint),
        borderRadius: AppRadius.brSm,
      ),
      child: Icon(
        BoutiqueFamilyStyle.iconOf(family),
        size: AppDimensions.finFeesEditIcon,
        color: accent,
      ),
    );
  }
}
