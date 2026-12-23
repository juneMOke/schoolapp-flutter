import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';

/// Le bouton blanc à contour clair de l'écran (« Nouveau frais », « Frais
/// pour ce cycle », « Annuler ») : [height] dessinée, cible de 48.
class FinFeesButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double height;

  const FinFeesButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
    this.tooltip,
    this.height = AppDimensions.finFeesPanelButton,
  });

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    final style = OutlinedButton.styleFrom(
      minimumSize: Size(0, height),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      backgroundColor: AppColors.surfaceRaised,
      foregroundColor: AppColors.financeInk,
      side: const BorderSide(color: AppColors.finFeesButtonBorder),
      shape: const StadiumBorder(),
      textStyle: FinFeesType.strong,
    );
    final text = Text(label, textAlign: TextAlign.center);
    final button = icon == null
        ? OutlinedButton(onPressed: onPressed, style: style, child: text)
        : OutlinedButton.icon(
            onPressed: onPressed,
            style: style,
            icon: Icon(icon, size: AppDimensions.finFeesEditIcon),
            label: text,
          );
    final tip = tooltip;
    return tip == null ? button : Tooltip(message: tip, child: button);
  }
}
