import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Les couleurs d'une note : sous la moitié des points, la terre cuite.
abstract final class PalmaresTones {
  /// La moitié des points (P12) : fixe, indépendante du seuil de réussite.
  static const halfPercent = 50.0;

  static const pass = AppColors.bleuArdoise;
  static const below = AppColors.terreCuite;
  static const belowInk = AppColors.terreCuiteDark;
  static const belowSurface = AppColors.terreCuiteSoft;

  /// Opacité du filet d'un groupe de mention : la couleur de la mention,
  /// adoucie (maquette).
  static const groupRuleAlpha = 0.35;

  /// La lueur des places 1 à 3 en cérémonie : opacité de l'or au plus bas,
  /// et ce qu'elle gagne au plus fort de la respiration.
  static const glowAlphaMin = 0.25;
  static const glowAlphaSpan = 0.45;

  static bool isBelow(double? percent) =>
      percent != null && percent < halfPercent;
}
