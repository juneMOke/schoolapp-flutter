import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les couleurs d'une note : sous la moitié des points, la terre cuite.
abstract final class PalmaresTones {
  /// La moitié des points (P12) : fixe, indépendante du seuil de réussite.
  static const halfPercent = 50.0;

  static const pass = AppColors.bleuArdoise;
  static const below = AppColors.terreCuite;
  static const belowInk = AppColors.terreCuiteDark;
  static const belowSurface = AppColors.terreCuiteSoft;

  static bool isBelow(double? percent) =>
      percent != null && percent < halfPercent;
}
