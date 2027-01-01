import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/presentation/helpers/boutique_money_format.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_cubit.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/price_grid_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/price_input.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « 10 $ partout » : le prix du premier niveau du cycle sur les autres.
/// Déjà tous égaux : « même prix », inactif.
class PriceShortcut extends StatelessWidget {
  final BoutiqueArticle article;
  final List<String> levelIds;
  final PriceGridState grid;
  final PriceGridCubit cubit;

  const PriceShortcut({
    super.key,
    required this.article,
    required this.levelIds,
    required this.grid,
    required this.cubit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cells = {
      for (final id in levelIds) PriceGridCubit.cellOf(article, id),
    };
    final prices = {for (final c in cells) PriceInput.parse(grid.textOf(c))};
    final first = PriceInput.parse(grid.textOf(cells.first));
    final active = prices.length > 1 && first != null && !grid.saving;
    return TextButton(
      onPressed: active
          ? () => cubit.fill(cells, PriceInput.format(first))
          : null,
      style: TextButton.styleFrom(
        minimumSize: Size(
          0,
          pointerTarget(context, AppDimensions.finFeesPanelButton),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.standard,
        foregroundColor: AppColors.financeInk,
        disabledForegroundColor: AppColors.textMuted,
        backgroundColor: AppColors.surfaceRaised,
        side: BorderSide(
          color: active ? AppColors.finCollectCheckBorder : AppColors.border,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.brSm),
        textStyle: AppTypography.labelSmall.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(
        active
            ? l10n.boutiqueStockPriceEverywhere(
                BoutiqueMoneyFormat.compact(first, article.currency),
              )
            : l10n.boutiqueStockSamePrice,
      ),
    );
  }
}
