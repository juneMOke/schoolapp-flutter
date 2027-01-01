import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/pricing_mode.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/article_editor_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/popins/popin_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_field.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le prix : unique, ou un par niveau, tous obligatoires. « Même prix pour
/// tous » remplit la grille.
class EditorPrice extends StatefulWidget {
  final ArticleEditorCubit cubit;
  final AcademicYearContext year;

  const EditorPrice({super.key, required this.cubit, required this.year});

  @override
  State<EditorPrice> createState() => _EditorPriceState();
}

class _EditorPriceState extends State<EditorPrice> {
  String _all = '';

  String get _symbol =>
      BoutiqueMoneyFormat.symbolOf(widget.cubit.request.currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = widget.cubit;
    final s = cubit.state;
    final unique = s.pricingMode == PricingMode.prixUnique;
    final sales = s.saleCount;
    return KubaPopinCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              PopinCardTitle(
                icon: Icons.sell_outlined,
                label: l10n.boutiqueStockPrice,
              ),
              ResultsSegmented<PricingMode>(
                value: s.pricingMode,
                options: [
                  (PricingMode.prixUnique, l10n.boutiqueStockPriceUnique),
                  (PricingMode.prixParNiveau, l10n.boutiqueStockPriceLevels),
                ],
                onChanged: cubit.setPricingMode,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (unique)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox(
                width: AppDimensions.boutiqueStockPriceWidth,
                child: _field(
                  l10n.boutiqueStockPriceIn(_symbol),
                  s.unitPrice,
                  cubit.setUnitPrice,
                ),
              ),
            )
          else ...[
            _sameForAll(l10n),
            const SizedBox(height: AppSpacing.md),
            _levels(context),
          ],
          if (cubit.priceChanged) ...[
            const SizedBox(height: AppSpacing.sm),
            StockNote(
              icon: Icons.lock_outline_rounded,
              fill: AppColors.bleuArdoiseSoft,
              ink: AppColors.bleuArdoise,
              text: sales == null || sales == 0
                  ? l10n.boutiqueStockPriceKept
                  : l10n.boutiqueStockPriceKeptSales(sales),
            ),
          ],
        ],
      ),
    );
  }

  Widget _field(String label, String value, ValueChanged<String> onChanged) =>
      StockField(
        value: value,
        hint: '0',
        suffix: _symbol,
        align: TextAlign.end,
        decimal: true,
        formatters: PriceInput.formatters,
        semanticLabel: label,
        onChanged: onChanged,
      );

  Widget _sameForAll(AppLocalizations l10n) {
    final ready = PriceInput.parse(_all) != null;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.boutiqueStockSameForAll,
          style: AppTypography.finance.copyWith(color: AppColors.financeInk),
        ),
        SizedBox(
          width: AppDimensions.boutiqueStockGridField,
          child: _field(
            l10n.boutiqueStockSameForAll,
            _all,
            (v) => setState(() => _all = v),
          ),
        ),
        KubaButton(
          label: l10n.boutiqueStockApply,
          tone: KubaButtonTone.outline,
          height: AppDimensions.boutiqueStockButton,
          onPressed: ready ? () => widget.cubit.fillLevels(_all) : null,
        ),
      ],
    );
  }

  Widget _levels(BuildContext context) {
    final cubit = widget.cubit;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final bundle in widget.year.schoolLevelGroups)
          for (final level in bundle.levels)
            SizedBox(
              width: AppDimensions.boutiqueStockLevelTile * scale,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    level.name,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _field(
                    level.name,
                    cubit.state.levelPrices[level.id] ?? '',
                    (v) => cubit.setLevelPrice(level.id, v),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}
