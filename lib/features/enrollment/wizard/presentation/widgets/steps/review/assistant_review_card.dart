import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_step_meta.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une carte de Vérifier : l'étape, ce qui a été saisi, et « Modifier » —
/// ou « Compléter » quand l'étape laisse un manque au dossier.
class AssistantReviewCard extends StatelessWidget {
  final AssistantStep step;
  final String title;
  final List<String> lines;
  final bool toComplete;
  final VoidCallback onEdit;

  /// La première ligne en gras (le nom).
  final bool strongFirst;

  /// Un début en gras par ligne (« 6ème primaire » · …, le nom du tuteur).
  final List<String?> leads;

  const AssistantReviewCard({
    super.key,
    required this.step,
    required this.title,
    required this.lines,
    required this.toComplete,
    required this.onEdit,
    this.strongFirst = false,
    this.leads = const [],
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: toComplete
            ? AppColors.asstReviewPending
            : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: AppDimensions.asstStepTrack, color: step.tone),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          step.icon,
                          size: AppDimensions.asstStepGlyph,
                          color: step.tone,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            title,
                            style: AppTypography.titleSmall.copyWith(
                              color: AppColors.bleuProfond,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: onEdit,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: step.tone,
                            side: BorderSide(
                              color: step.tone.withValues(alpha: 0.5),
                            ),
                            shape: const StadiumBorder(),
                            // Pastille compacte de la maquette ; la zone de
                            // toucher reste à 48 dp (tapTargetSize.padded).
                            minimumSize: const Size(
                              0,
                              AppDimensions.asstReviewPillHeight,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            visualDensity: VisualDensity.compact,
                            tapTargetSize: MaterialTapTargetSize.padded,
                            textStyle: AppTypography.labelMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: AppDimensions.asstStepGlyphCompact,
                          ),
                          label: Text(
                            toComplete
                                ? l10n.asstReviewComplete
                                : l10n.asstReviewEdit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final (i, line) in lines.indexed)
                      Text.rich(
                        TextSpan(
                          children: [
                            if (i < leads.length && leads[i] != null)
                              TextSpan(
                                text: leads[i],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            TextSpan(text: line),
                          ],
                        ),
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: strongFirst && i == 0
                              ? FontWeight.w700
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
