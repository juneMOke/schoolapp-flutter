import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_dialog.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Supprimer cette saisie ? » (R18, M14) : ton rouge, anneau autour de
/// l'icône, lignes en cascade ; le focus va à « Garder la saisie ».
class AssistantDiscardDialog extends StatelessWidget {
  final String eyebrow;

  /// Le dossier supprimé, avec la pastille « Brouillon » (capture R18).
  final AssistantLeaveSummary? summary;

  const AssistantDiscardDialog({
    super.key,
    required this.eyebrow,
    this.summary,
  });

  static Future<bool> show(
    BuildContext context, {
    required String eyebrow,
    AssistantLeaveSummary? summary,
  }) async =>
      await EteeloCardDialog.show<bool>(
        context,
        AssistantDiscardDialog(eyebrow: eyebrow, summary: summary),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool discard) => Navigator.of(context).pop(discard);
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
    );
    var line = 0;
    Widget cascade(Widget w) => AssistantRise(
      delay:
          AppMotion.entrance -
          AppMotion.lineStagger +
          AppMotion.lineStagger * ++line,
      child: w,
    );
    return AssistantAlertEntrance(
      child: EteeloCardDialog(
        titleStyle: AppTypography.serifDialogTitle,
        eyebrow: eyebrow,
        uppercaseEyebrow: false,
        titleMaxLines: 2,
        maxWidth: AppDimensions.asstDialogMaxWidth,
        spreadActions: true,
        title: l10n.asstDiscardTitle,
        leading: const AssistantPulseRing(
          color: AppColors.error,
          delay: AppMotion.alertRingDelay,
          borderRadius: AppRadius.brMd,
          child: AssistantLeaveBadge(
            icon: Icons.error_outline_rounded,
            ink: AppColors.error,
          ),
        ),
        onClose: () => close(false),
        onSubmit: () => close(false),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            cascade(Text(l10n.asstDiscardBody, style: text)),
            const SizedBox(height: AppSpacing.md),
            if (summary case final s?) ...[
              cascade(
                AssistantLeaveSummaryCard(
                  summary: s,
                  pill: l10n.feDossierDraft,
                  ink: AppColors.bleuArdoise,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            cascade(
              AssistantLeaveLine(
                icon: Icons.people_outline_rounded,
                tint: AppColors.asstStepTarget,
                child: Text(l10n.asstDiscardNoBill, style: text),
              ),
            ),
          ],
        ),
        actions: [
          EteeloButton.dangerOutline(
            label: l10n.asstDiscardConfirm,
            icon: Icons.delete_outline_rounded,
            onPressed: () => close(true),
            fullWidth: false,
          ),
          EteeloButton.primary(
            label: l10n.asstDiscardKeep,
            icon: Icons.edit_outlined,
            onPressed: () => close(false),
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}
