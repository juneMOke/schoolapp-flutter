import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/cart_line.dart';
import 'package:school_app_flutter/features/boutique/domain/boutique_price_resolver.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/cart_checkout.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/bloc/pos_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/pos/helpers/pos_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le prix de l'ajout, le panier tel qu'il deviendrait, et les deux gestes.
class PosAddFoot extends StatelessWidget {
  final BoutiqueArticle article;
  final PosState state;
  final Map<String?, int> quantities;
  final CartBeneficiary? student;

  /// Le bouton, d'où part l'article qui vole vers le panier.
  final Key addKey;
  final VoidCallback? onAdd;

  const PosAddFoot({
    super.key,
    required this.article,
    required this.state,
    required this.quantities,
    required this.student,
    required this.addKey,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = quantities.values.fold(0, (sum, n) => sum + n);
    final unit = BoutiquePriceResolver.resolve(
      article,
      levelId: student?.schoolLevelId,
    );
    // Le panier tel qu'il serait : même calcul que l'encaissement.
    final cart = state.cart.add(
      article,
      quantities: quantities,
      beneficiary: student,
      keyOf: () => '',
    );
    final after = CartCheckout.of(cart, usdToCdf: state.rate);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              unit == null
                  ? l10n.boutiquePosTimesLevel(count)
                  : l10n.boutiquePosTimesPrice(
                      count,
                      PosText.money(unit, article.currency),
                      PosText.money(unit * count, article.currency),
                    ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text.rich(
              TextSpan(
                text: l10n.boutiquePosAfterAdd(PosText.due(after)),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
                children: [
                  TextSpan(
                    text:
                        ' · ${l10n.boutiquePosArticles(cart.articleCount)}'
                        '${unit == null ? ' ${l10n.boutiquePosPriceWithStudent}' : ''}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            KubaButton(
              label: l10n.boutiquePosCancel,
              tone: KubaButtonTone.outline,
              onPressed: () => Navigator.of(context).pop(),
            ),
            KubaButton(
              key: addKey,
              icon: Icons.shopping_bag_outlined,
              label: l10n.boutiquePosAdd(count),
              onPressed: onAdd,
            ),
          ],
        ),
      ],
    );
  }
}
