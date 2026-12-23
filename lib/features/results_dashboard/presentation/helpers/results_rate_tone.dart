import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// La teinte d'un **taux** de réussite : rouge sous le seuil, vert à
/// seuil + 20, ocre entre les deux. Jugée sur le nombre affiché : « 70 % »
/// est toujours vert.
Color resultsRateTone(double? value, int seuil) {
  if (value == null) return AppColors.rdNeutral;
  final shown = value.round();
  if (shown < seuil) return AppColors.rdLate;
  return shown >= seuil + 20 ? AppColors.rdReady : AppColors.rdAlmost;
}
