import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/stock_gesture_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_field.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case par taille, avec ce qui est disponible aujourd'hui dessous.
class ReceptionQuantities extends StatelessWidget {
  final StockGestureCubit cubit;
  final BoutiqueArticle article;

  const ReceptionQuantities({
    super.key,
    required this.cubit,
    required this.article,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final sizes = article.sizeScheme.stockKeys;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PopinCardTitle(
            icon: Icons.download_rounded,
            label: l10n.boutiqueStockQuantities,
            iconColor: AppColors.gestureOk,
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (i, size) in sizes.indexed)
                SizedBox(
                  width: AppDimensions.boutiqueStockFieldWidth * scale,
                  child: _cell(l10n, size, first: i == 0),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cell(AppLocalizations l10n, String? size, {required bool first}) {
    final level = cubit.request.shelf.stock.levelOf(article, size);
    final name = size == null
        ? l10n.boutiqueStockNoSize
        : articleSizeText(l10n, size);
    final empty =
        level.stateFor(article.alertThreshold) == StockState.outOfStock;
    final typed = cubit.state.typed[size];
    return Column(
      children: [
        Text(
          name,
          textAlign: TextAlign.center,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        StockField(
          value: typed == null ? '' : '$typed',
          hint: '0',
          autofocus: first,
          semanticLabel: '${article.label}, $name',
          formatters: StockField.units,
          onChanged: (text) => cubit.setQuantity(size, int.tryParse(text)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          level.reserved > 0
              ? l10n.boutiqueStockQuantityHint(level.available, level.reserved)
              : l10n.boutiqueStockQuantityHintPlain(level.available),
          textAlign: TextAlign.center,
          style: AppTypography.labelSmall.copyWith(
            color: empty
                ? StockPill.toneOf(StockState.outOfStock).strong
                : AppColors.textMutedAa,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
