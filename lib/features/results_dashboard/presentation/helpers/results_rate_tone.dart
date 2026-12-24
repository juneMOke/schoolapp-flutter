import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// La teinte d'un **taux** de réussite : rouge sous le seuil, vert à
/// seuil + 20, ocre entre les deux. Jugée sur le nombre affiché : « 70 % »
/// est toujours vert, et 49,6, qui s'affiche « 49 % », est rouge.
Color resultsRateTone(double? value, int seuil) {
  if (value == null) return AppColors.rdNeutral;
  if (value < seuil) return AppColors.rdLate;
  return value.round() >= seuil + 20 ? AppColors.rdReady : AppColors.rdAlmost;
}
