import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_field.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une case de la grille : le prix, ou le champ qui le change. Enregistrée,
/// elle s'éclaire en vert (M10).
class PriceCellView extends StatelessWidget {
  final BoutiqueArticle article;
  final String levelId;
  final String levelName;
  final PriceGridState grid;
  final PriceGridCubit cubit;
  final FocusNode focusNode;
  final VoidCallback onEnter;

  /// La colonne est sous la souris.
  final bool hovered;

  /// Ouvre la saisie sur cette case ; `null` : consultation.
  final VoidCallback? onEdit;

  const PriceCellView({
    super.key,
    required this.article,
    required this.levelId,
    required this.levelName,
    required this.grid,
    required this.cubit,
    required this.focusNode,
    required this.onEnter,
    required this.hovered,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cell = PriceGridCubit.cellOf(article, levelId);
    final label = l10n.boutiqueStockGridCell(article.label, levelName);
    if (grid.editing) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: StockField(
          value: grid.textOf(cell),
          suffix: BoutiqueMoneyFormat.symbolOf(article.currency),
          align: TextAlign.end,
          decimal: true,
          formatters: PriceInput.formatters,
          enabled: !grid.saving,
          invalid: grid.isInvalid(cell) || grid.stale.contains(cell),
          changed: grid.isChanged(cell),
          semanticLabel: label,
          focusNode: focusNode,
          onEnter: onEnter,
          onChanged: (text) => cubit.type(cell, text),
        ),
      );
    }
    return EtFlash(
      flashId: grid.flashed.contains(cell) ? grid.flashSeq : null,
      tone: EtTone.ok,
      delay: Duration.zero,
      borderRadius: AppRadius.brSm,
      child: _read(context, l10n, label),
    );
  }

  Widget _read(BuildContext context, AppLocalizations l10n, String label) {
    final cents = PriceGridCubit.priceOf(article, levelId);
    final onEdit = this.onEdit;
    final unique = article.pricingMode == PricingMode.prixUnique;
    // Le crayon tient sur la ligne du prix : la mention garde toute la case.
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (onEdit != null)
              // Au doigt, pas de survol : le crayon se voit au repos (Q11).
              AnimatedOpacity(
                opacity: hovered || !isMousePlatform(context) ? 1 : 0,
                duration: etDuration(context, AppMotion.micro),
                child: const Icon(
                  Icons.edit_outlined,
                  size: AppDimensions.finFeesMarkerIcon,
                  color: AppColors.textMutedAa,
                ),
              ),
            const SizedBox(width: AppSpacing.tight),
            Flexible(
              child: Text(
                cents == null
                    ? '—'
                    : BoutiqueMoneyFormat.compact(cents, article.currency),
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        if (cents != null)
          Text(
            unique ? l10n.boutiqueStockUniquePrice : l10n.boutiqueStockPerLevel,
            textAlign: TextAlign.end,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textMutedAa,
              fontWeight: FontWeight.w400,
            ),
          ),
      ],
    );
    final box = ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.finFeesGridRowHeight,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: content,
      ),
    );
    return onEdit == null
        ? box
        : Semantics(
            button: true,
            label: label,
            child: InkWell(
              borderRadius: AppRadius.brSm,
              onTap: onEdit,
              child: box,
            ),
          );
  }
}
