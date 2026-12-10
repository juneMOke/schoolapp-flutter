import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « ← Classe 7e A · Fiche de l'élève » et ‹ 2 / 11 › (I10).
class ClassResultsSheetNav extends StatelessWidget {
  final String classe;
  final int index;
  final int count;
  final VoidCallback onBack;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ClassResultsSheetNav({
    super.key,
    required this.classe,
    required this.index,
    required this.count,
    required this.onBack,
    this.onPrevious,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pill = OutlinedButton.styleFrom(
      foregroundColor: AppColors.bleuProfond,
      backgroundColor: AppColors.surfaceRaised,
      minimumSize: const Size(
        AppDimensions.minTouchTarget,
        AppDimensions.minTouchTarget,
      ),
      side: const BorderSide(color: AppColors.rtbCellBorder),
      shape: const StadiumBorder(),
      textStyle: AppTextStyles.action,
    );
    final square = OutlinedButton.styleFrom(
      foregroundColor: AppColors.bleuProfond,
      backgroundColor: AppColors.surfaceRaised,
      minimumSize: const Size(
        AppDimensions.minTouchTarget,
        AppDimensions.minTouchTarget,
      ),
      padding: EdgeInsets.zero,
      side: const BorderSide(color: AppColors.rtbCellBorder),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
      ),
    );
    // Au téléphone, le retour cède la place : son libellé s'abrège et
    // l'intitulé « Fiche élève » se tait.
    final wide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.classResultsCardsMax;
    final back = OutlinedButton.icon(
      onPressed: onBack,
      icon: const Icon(Icons.arrow_back),
      label: Text(
        l10n.rclSheetBack(classe),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      style: pill,
    );
    return Row(
      children: [
        if (wide)
          // Flexible : un nom de classe long s'abrège au lieu de déborder.
          Flexible(child: back)
        else
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: back,
            ),
          ),
        const SizedBox(width: AppDimensions.spacingS),
        if (wide)
          Expanded(
            child: Text(
              l10n.rclSheetEyebrow,
              style: AppTextStyles.body.copyWith(color: AppColors.textMuted),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Tooltip(
          message: l10n.rclSheetPrevious,
          child: OutlinedButton(
            onPressed: onPrevious,
            style: square,
            child: const Icon(Icons.chevron_left),
          ),
        ),
        if (index >= 0)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingS,
            ),
            child: Text(
              l10n.rclSheetPosition(index + 1, count),
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.bleuProfond,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        Tooltip(
          message: l10n.rclSheetNext,
          child: OutlinedButton(
            onPressed: onNext,
            style: square,
            child: const Icon(Icons.chevron_right),
          ),
        ),
      ],
    );
  }
}
