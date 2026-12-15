import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';

/// Un filtre posé, effaçable : « Sans tuteur ✕ », « Moyenne 40-49 % ✕ ».
/// Il se soulève au survol ; la croix retire le filtre. Né dans Résultats
/// par classe, partagé avec la liste nominative des inscriptions.
class ResultsFilterChip extends StatelessWidget {
  final String label;

  /// L'infobulle et le nom de la croix au lecteur d'écran.
  final String clearLabel;
  final VoidCallback onClear;

  const ResultsFilterChip({
    super.key,
    required this.label,
    required this.clearLabel,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) => ResultsLift(
    radius: AppDimensions.rtbChipRadius,
    child: InputChip(
      label: Text(label),
      labelStyle: AppTextStyles.caption.copyWith(
        color: AppColors.bleuProfond,
        fontWeight: FontWeight.w600,
      ),
      backgroundColor: AppColors.rtbGroupSelectedSurface,
      side: const BorderSide(color: AppColors.rtbGroupSelectedBorder),
      onDeleted: onClear,
      deleteButtonTooltipMessage: clearLabel,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    ),
  );
}
