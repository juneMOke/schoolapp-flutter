import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';

/// Une caisse = une couleur (bandeau, rythme, rubriques, journal).
abstract final class FinDashLook {
  static Color ink(String currency) => switch (currency) {
    'CDF' => AppColors.finDashCdf,
    _ => AppColors.finDashUsd,
  };

  static Color wash(String currency) => switch (currency) {
    'CDF' => AppColors.finDashCdfWash,
    _ => AppColors.finDashUsdWash,
  };

  static Color washBorder(String currency) => switch (currency) {
    'CDF' => AppColors.finDashCdfWashBorder,
    _ => AppColors.finDashUsdWashBorder,
  };

  /// La couleur d'une rubrique, par son rang dans la caisse.
  static Color feeItem(int rank) =>
      AppColors.finDashFeeItemPalette[rank %
          AppColors.finDashFeeItemPalette.length];

  /// Les rubriques d'une caisse par montant décroissant, la part non
  /// ventilée toujours en dernier (avenant C6) : c'est un reste, pas une
  /// rubrique.
  static List<FinFeeItemShare> sortedShares(List<FinFeeItemShare> items) =>
      [...items]..sort((a, b) {
        if (a.isUnallocated != b.isUnallocated) {
          return a.isUnallocated ? 1 : -1;
        }
        return b.amount.amountInCents.compareTo(a.amount.amountInCents);
      });

  /// Une couleur par rubrique, la même dans les deux caisses et sur les
  /// pastilles du journal (maquette : « Fournitures » est ocre partout) :
  /// dans l'ordre où les rubriques paraissent, dollars puis francs.
  static Map<String, Color> feeItemColors(
    Map<String, List<FinFeeItemShare>> byFeeItem,
  ) {
    final colors = <String, Color>{};
    for (final currency in const ['USD', 'CDF']) {
      for (final item in sortedShares(byFeeItem[currency] ?? const [])) {
        final id = item.feeItemId;
        if (id == null || item.isUnallocated || colors.containsKey(id)) {
          continue;
        }
        colors[id] = feeItem(colors.length);
      }
    }
    return colors;
  }
}
