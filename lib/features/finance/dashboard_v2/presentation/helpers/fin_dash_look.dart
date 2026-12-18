import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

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

  /// Les initiales d'un élève (« Mbuyi Mwamba Éric » → « MÉ »).
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1 ? parts.last.characters.first : '';
    return '$first$last'.toUpperCase();
  }

  /// La teinte d'un avatar, stable pour un même élève.
  static Color avatar(String seed) {
    const palette = [
      AppColors.terreCuite,
      AppColors.finDashPartialInk,
      AppColors.vertSavane,
      AppColors.bleuArdoise,
    ];
    return palette[seed.hashCode.abs() % palette.length];
  }
}
