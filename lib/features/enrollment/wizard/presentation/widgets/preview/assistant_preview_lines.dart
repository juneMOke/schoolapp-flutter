import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_step.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/preview/assistant_preview_texts.dart';

/// Les cinq lignes de l'aperçu (D4) sur fond clair ; une ligne d'une étape
/// déjà atteinte y mène (I3).
class AssistantPreviewLines extends StatelessWidget {
  final AssistantPreviewTexts texts;
  final bool Function(AssistantStep step) canOpen;
  final ValueChanged<AssistantStep> onOpen;

  const AssistantPreviewLines({
    super.key,
    required this.texts,
    required this.canOpen,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Column(
          children: [
            for (final line in texts.preview.lines)
              _Line(
                line: line,
                label: texts.lineLabel(line),
                note: texts.note(line),
                onTap: canOpen(line.step) ? () => onOpen(line.step) : null,
              ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final PreviewLine line;
  final String label;
  final String note;
  final VoidCallback? onTap;

  const _Line({
    required this.line,
    required this.label,
    required this.note,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (ink, glyph) = switch (line.tone) {
      PreviewTone.ok => (AppColors.success, Icons.check_rounded),
      PreviewTone.later => (AppColors.warning, Icons.remove_rounded),
      PreviewTone.missing => (AppColors.error, Icons.priority_high_rounded),
    };
    return Semantics(
      button: onTap != null,
      label: '$label, $note',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.tight,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppDimensions.asstPreviewLineDot,
                  height: AppDimensions.asstPreviewLineDot,
                  decoration: BoxDecoration(
                    color: ink.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    glyph,
                    size: AppDimensions.asstStepGlyphCompact,
                    color: ink,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTypography.labelLarge.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: AppDimensions.asstPreviewLineLabel,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: line.tone == PreviewTone.missing
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
