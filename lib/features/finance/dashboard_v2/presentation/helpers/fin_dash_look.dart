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

  /// Les natures courantes, à la couleur qu'elles ont au guichet et au barème.
  /// Elle ne dépend ni du rang ni de la période : « Inscription » reste verte
  /// un jour où elle rapporte le plus.
  static const _byNature = {
    'TUITION': AppColors.bleuArdoise,
    'BOOKS': AppColors.orDoux,
    'SUPPLIES': AppColors.orDoux,
    'REGISTRATION': AppColors.vertSavane,
    'ENROLLMENT': AppColors.vertSavane,
    'ACTIVITY': AppColors.finBillActivities,
  };

  /// Une couleur par rubrique, la même dans les deux caisses et sur les
  /// pastilles du journal (maquette : « Fournitures » est ocre partout) : celle
  /// de sa nature, sinon la première encore libre.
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
        final own = _byNature[item.feeCode];
        colors[id] = own != null && !colors.containsValue(own)
            ? own
            : _free(colors.values);
      }
    }
    return colors;
  }

  /// La première couleur qu'aucune rubrique ne porte ni ne réserve.
  static Color _free(Iterable<Color> used) {
    for (final c in AppColors.finDashFeeItemPalette) {
      if (!used.contains(c) && !_byNature.containsValue(c)) return c;
    }
    return feeItem(used.length);
  }
}
