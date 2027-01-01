import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/saisie_draft_controller.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation/subject_editor.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La barre de la saisie : combien de notes sont posées, et « Enregistrer ».
class MarksBar extends StatelessWidget {
  final SaisieDraftController draft;
  final int total;

  /// Les parents voient déjà ces notes : enregistrer, c'est corriger.
  final bool published;
  final bool saving;
  final VoidCallback onSave;

  const MarksBar({
    super.key,
    required this.draft,
    required this.total,
    required this.published,
    required this.saving,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context)!;
      final errors = draft.errorCount;
      final done = draft.enteredCount;
      return EvaluationBar(
        lead: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.xs,
          children: [
            Text(
              errors > 0
                  ? l10n.crsEdMarkErrors(
                      errors,
                      SuiviLabels.points(context, draft.maxPoints),
                    )
                  : draft.dirty
                  ? l10n.crsEdUnsaved(done, total)
                  : published
                  ? l10n.crsEdTouchToCorrect
                  : l10n.crsEdSaved(done, total),
              style: AppTypography.titleSmall.copyWith(
                color: errors > 0 ? AppColors.error : AppColors.textPrimary,
              ),
            ),
            SizedBox(
              width: AppDimensions.crsSaveGauge,
              child: ResultsGauge(
                percent: total == 0 ? 0 : done / total * 100,
                color: AppColors.vertSavane,
              ),
            ),
          ],
        ),
        actions: [
          KubaButton(
            label: published ? l10n.crsEdCorrect : l10n.crsEdSave,
            icon: Icons.check_rounded,
            busy: saving,
            onPressed: draft.savableDirtyIds.isEmpty || saving ? null : onSave,
          ),
        ],
      );
    },
  );
}
