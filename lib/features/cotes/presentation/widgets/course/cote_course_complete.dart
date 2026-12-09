import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/domain/entities/cote_classe.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Mathématiques complet pour P3. Cours suivant : Sciences » (S13) : la
/// coche saute et émet un halo vert ; « Passer à Sciences » ouvre le
/// prochain cours incomplet.
class CoteCourseComplete extends StatelessWidget {
  final String branche;
  final String stepName;
  final CoteCours? next;
  final VoidCallback onGoNext;

  const CoteCourseComplete({
    super.key,
    required this.branche,
    required this.stepName,
    required this.next,
    required this.onGoNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final following = next;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.coteCompleteSurface,
          borderRadius: BorderRadius.circular(
            AppDimensions.coteCourseCellRadius,
          ),
          border: Border.all(color: AppColors.coteCompleteBorder),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ResultsHalo(
                  active: true,
                  color: AppColors.vertSavane,
                  child: ResultsPop(
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: AppDimensions.coteCompleteCheck,
                      color: AppColors.vertSavane,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: l10n.coteCourseCompleteLead(branche),
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' ${following == null ? l10n.coteCourseCompleteAll(stepName) : l10n.coteCourseCompleteNext(stepName, following.branche)}',
                        ),
                      ],
                    ),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            if (following != null)
              FilledButton.icon(
                onPressed: onGoNext,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(l10n.coteCourseCompleteGo(following.branche)),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terreCuite,
                  foregroundColor: AppColors.textOnDark,
                  minimumSize: const Size(0, AppDimensions.minTouchTarget),
                  shape: const StadiumBorder(),
                  textStyle: AppTypography.labelLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
