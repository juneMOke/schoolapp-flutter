import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_gesture.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_field.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne par taille : théorique, compté, écart. Une case vide n'est pas
/// comptée (R6). Un stock de départ n'a pas de théorique.
class InventoryCounts extends StatelessWidget {
  final StockGestureCubit cubit;
  final BoutiqueArticle article;

  const InventoryCounts({
    super.key,
    required this.cubit,
    required this.article,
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
            icon: Icons.checklist_rounded,
            label: l10n.boutiqueStockCounting,
            iconColor: AppColors.gestureWarn,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (i, size) in sizes.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: _line(context, l10n, size, first: i == 0),
            ),
        ],
      ),
    );
  }

  Widget _line(
    BuildContext context,
    AppLocalizations l10n,
    String? size, {
    required bool first,
  }) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final counted = cubit.state.typed[size];
    final opening = cubit.state.kind == StockGestureKind.opening;
    final expected = cubit.expectedOf(size);
    final name = size == null ? article.label : articleSizeText(l10n, size);
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Row(
      children: [
        // Étroit ou agrandi, le théorique passe sous la taille.
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            children: [
              Text(
                name,
                style: AppTypography.finance.copyWith(
                  color: AppColors.financeInk,
                ),
              ),
              if (!opening)
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '${l10n.boutiqueStockExpected} '),
                      TextSpan(
                        text: '$expected',
                        style: const TextStyle(
                          color: AppColors.financeInk,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  style: muted,
                ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        SizedBox(
          width: AppDimensions.boutiqueStockCountWidth,
          child: StockField(
            value: counted == null ? '' : '$counted',
            hint: l10n.boutiqueStockCounted,
            autofocus: first,
            semanticLabel: '$name, ${l10n.boutiqueStockCounted}',
            formatters: StockField.units,
            onChanged: (text) => cubit.setQuantity(size, int.tryParse(text)),
          ),
        ),
        if (!opening) ...[
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: AppDimensions.boutiqueStockFieldWidth * scale,
            child: counted == null
                ? null
                : Text(
                    counted == expected
                        ? l10n.boutiqueStockMatches
                        : BoutiqueStockText.signed(counted - expected),
                    textAlign: TextAlign.end,
                    style: AppTypography.finance.copyWith(
                      color: counted == expected
                          ? EtTone.ok.strong
                          : counted > expected
                          ? EtTone.warn.strong
                          : EtTone.danger.strong,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ],
      ],
    );
  }
}
