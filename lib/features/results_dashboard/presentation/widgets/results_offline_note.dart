import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Hors ligne, la dernière réponse gardée pour cette question : datée, et
/// dite comme telle. Clôture et listes d'élèves demandent le réseau.
class ResultsOfflineNote extends StatelessWidget {
  final DateTime at;

  const ResultsOfflineNote({super.key, required this.at});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingM - AppDimensions.spacingXS,
          vertical: AppDimensions.spacingS,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: AppDimensions.spacingM + AppDimensions.spacingXS,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text(
                l10n.rtbOfflineCopy(ResultsFormat.instant(context, at)),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
