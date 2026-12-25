import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une puce de la zone d'erreur d'un reçu : un motif, ou la réponse à
/// « L'argent est-il rendu ? ». Au doigt elle réserve 48 dp ; à la souris,
/// les rangées se serrent.
class ReceiptChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color tone;
  final VoidCallback? onSelected;

  const ReceiptChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.tone,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    showCheckmark: false,
    selectedColor: tone,
    backgroundColor: AppColors.surfaceRaised,
    side: BorderSide(color: selected ? tone : AppColors.finReceiptBorder),
    labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
    labelStyle: AppTypography.labelSmall.copyWith(
      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      color: selected ? AppColors.blancCasse : AppColors.financeBodyInk,
    ),
    materialTapTargetSize: isMousePlatform(context)
        ? MaterialTapTargetSize.shrinkWrap
        : MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    shape: const StadiumBorder(),
    onSelected: onSelected == null ? null : (_) => onSelected!(),
  );
}
