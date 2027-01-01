import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// L'œil de l'Encaissement (maquette) : un carré de 32 bleu très clair, qui
/// se remplit de bleu et grossit quand la ligne ou la carte est survolée.
/// La ligne ou la carte entière ouvre le même détail : c'est elle la cible.
class FinanceEyeButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  /// La carte est survolée ; `null` dans un tableau : la ligne le dit.
  final bool? hovered;

  const FinanceEyeButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.hovered,
  });

  @override
  Widget build(BuildContext context) => EteeloRowEyeButton(
    tooltip: tooltip,
    onPressed: onPressed,
    hovered: hovered,
    square: AppDimensions.finBillEye,
    rowIsTarget: true,
    restFill: AppColors.bleuArdoiseSoft,
    hoverFill: AppColors.bleuArdoise,
    restEdge: AppColors.finBillEyeBorder,
    borderRadius: AppRadius.brSm,
  );
}
