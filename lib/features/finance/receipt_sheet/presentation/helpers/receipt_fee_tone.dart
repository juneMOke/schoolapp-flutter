import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// La pastille d'un frais, de la même couleur que sa carte sur le compte :
/// inscription en vert, scolarité en bleu, fournitures en ocre. Un autre
/// frais prend la teinte de son rang dans le reçu.
Color receiptFeeTone(String label, int rank) {
  final name = label.toLowerCase();
  if (name.contains('inscription')) return AppColors.vertSavane;
  if (name.contains('scolarit') || name.contains('minerval')) {
    return AppColors.bleuArdoise;
  }
  if (name.contains('fourniture')) return AppColors.orDoux;
  return _others[rank % _others.length];
}

const _others = [
  AppColors.finBillActivities,
  AppColors.terreCuite,
  AppColors.finDashMm,
];
