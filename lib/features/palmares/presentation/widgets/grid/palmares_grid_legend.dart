import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_tones.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La ligne de légende sous l'en-tête de la grille (maquette v-grille) :
/// la consigne de tri, la pastille « Classé par … ✕ » quand une branche
/// classe la grille, le point or et « en rouge : sous la moitié ».
class PalmaresGridLegend extends StatelessWidget {
  final String? sortedName;
  final VoidCallback onClearSort;

  const PalmaresGridLegend({
    super.key,
    required this.sortedName,
    required this.onClearSort,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = AppTextStyles.caption.copyWith(
      color: AppColors.textSecondary,
    );
    final name = sortedName;
    return Wrap(
      spacing: AppDimensions.spacingM,
      runSpacing: AppDimensions.spacingS,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l10n.rplGridHint, style: caption),
        if (name != null)
          InputChip(
            label: Text(l10n.rplGridSortedChip(name)),
            labelStyle: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.bleuProfond,
            ),
            backgroundColor: AppColors.bleuArdoiseSoft,
            side: const BorderSide(color: AppColors.border),
            onDeleted: onClearSort,
            materialTapTargetSize: MaterialTapTargetSize.padded,
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppDimensions.rplGoldDot,
              height: AppDimensions.rplGoldDot,
              decoration: const BoxDecoration(
                color: AppColors.orDoux,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppDimensions.spacingXS),
            Flexible(child: Text(l10n.rplGridBestNote, style: caption)),
          ],
        ),
        Text(
          l10n.rplGridBelowLegend,
          style: caption.copyWith(color: PalmaresTones.belowInk),
        ),
      ],
    );
  }
}
