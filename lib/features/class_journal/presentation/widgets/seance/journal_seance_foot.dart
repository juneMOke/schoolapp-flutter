import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_journal/domain/services/journal_fill_rule.dart';
import 'package:school_app_flutter/features/class_journal/presentation/helpers/journal_texts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le pied de la saisie : ce qui manque ou que tout est gardé, vider, puis la
/// séance suivante ou « Terminé ». Fermer incomplet reste permis.
class JournalSeanceFoot extends StatelessWidget {
  final Set<JournalRequirement> missing;
  final bool saving;
  final bool failed;
  final bool canClear;
  final VoidCallback onClear;

  /// L'heure de la prochaine séance à remplir, et le geste qui l'ouvre.
  final (String, VoidCallback)? next;
  final VoidCallback onDone;

  const JournalSeanceFoot({
    super.key,
    required this.missing,
    required this.saving,
    required this.failed,
    required this.canClear,
    required this.onClear,
    required this.next,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (text, color) = failed
        ? (l10n.crsJnNotSaved, AppColors.error)
        : missing.isNotEmpty
        ? (JournalTexts.missing(l10n, missing), AppColors.warningInk)
        : saving
        ? (l10n.crsJnSaving, AppColors.textSecondary)
        : (l10n.crsJnAsYouType, AppColors.textSecondary);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            text,
            style: AppTypography.bodySmall.copyWith(color: color),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            if (canClear)
              IconButton(
                tooltip: l10n.crsJnClearDo,
                onPressed: onClear,
                icon: const Icon(
                  Icons.delete_sweep_outlined,
                  size: AppDimensions.agendaActionIcon,
                ),
                style: IconButton.styleFrom(
                  foregroundColor: AppColors.error,
                  fixedSize: const Size.square(AppDimensions.minTouchTarget),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.brMd,
                  ),
                ),
              ),
            if (next case (final hour, final open) when missing.isEmpty)
              Flexible(
                child: KubaButton(
                  label: l10n.crsJnNextLesson(hour),
                  icon: Icons.arrow_forward_rounded,
                  onPressed: open,
                ),
              )
            else
              Flexible(
                child: KubaButton(
                  label: l10n.crsJnFinished,
                  tone: missing.isEmpty
                      ? KubaButtonTone.primary
                      : KubaButtonTone.outline,
                  onPressed: onDone,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
