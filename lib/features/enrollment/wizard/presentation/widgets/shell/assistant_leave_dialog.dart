import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/motion/assistant_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_discard_box.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/shell/assistant_leave_parts.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois tons de la sortie (R16) : brouillon gardé, en cours
/// d'enregistrement, ou rien de gardé.
enum AssistantLeaveTone { kept, saving, lost }

/// La réponse à la fenêtre de sortie : rester, quitter, ou (v2.2, R17)
/// supprimer la saisie.
enum AssistantLeaveChoice { stay, leave, discard }

/// Le dossier tel qu'on le quitte : la carte récapitulative de la fenêtre.
class AssistantLeaveSummary {
  final String initials;
  final String name;

  /// « 3ème primaire · arrêté à l'étape 5 sur 8 · tuteurs ».
  final String detail;

  /// « 17h57 », vide si rien n'est encore enregistré.
  final String savedAt;

  const AssistantLeaveSummary({
    required this.initials,
    required this.name,
    required this.detail,
    required this.savedAt,
  });
}

/// La fenêtre « Quitter l'inscription ? ». Rend `true` pour quitter.
class AssistantLeaveDialog extends StatelessWidget {
  final AssistantLeaveTone tone;
  final AssistantLeaveSummary summary;

  /// Ce qui sera perdu (ton [AssistantLeaveTone.lost]).
  final List<String> lost;

  /// Le brouillon a échoué (et non : il n'est pas encore né).
  final bool saveFailed;

  const AssistantLeaveDialog({
    super.key,
    required this.tone,
    required this.summary,
    this.lost = const [],
    this.saveFailed = false,
  });

  static Future<AssistantLeaveChoice> show(
    BuildContext context, {
    required AssistantLeaveTone tone,
    required AssistantLeaveSummary summary,
    List<String> lost = const [],
    bool saveFailed = false,
  }) async =>
      await EteeloCardDialog.show<AssistantLeaveChoice>(
        context,
        AssistantLeaveDialog(
          tone: tone,
          summary: summary,
          lost: lost,
          saveFailed: saveFailed,
        ),
      ) ??
      AssistantLeaveChoice.stay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool leave) => Navigator.of(
      context,
    ).pop(leave ? AssistantLeaveChoice.leave : AssistantLeaveChoice.stay);
    final (Color ink, IconData glyph) = switch (tone) {
      AssistantLeaveTone.kept => (
        AppColors.success,
        Icons.check_circle_outline,
      ),
      AssistantLeaveTone.saving => (AppColors.warning, Icons.sync_rounded),
      AssistantLeaveTone.lost => (AppColors.error, Icons.error_outline_rounded),
    };
    final pill = switch (tone) {
      AssistantLeaveTone.kept when summary.savedAt.isNotEmpty =>
        l10n.asstLeaveSavedPill(summary.savedAt),
      AssistantLeaveTone.saving => l10n.asstLeaveSavingPill,
      _ => l10n.asstLeaveNotSavedPill,
    };
    final lead = switch (tone) {
      AssistantLeaveTone.kept => l10n.asstLeaveKept,
      AssistantLeaveTone.saving => l10n.asstLeaveSaving,
      AssistantLeaveTone.lost =>
        saveFailed ? l10n.asstLeaveLostFailed : l10n.asstLeaveLostNoDraft,
    };
    final text = AppTypography.bodyMedium.copyWith(
      color: AppColors.textPrimary,
    );
    var line = 0;
    // M11 : les lignes d'explication arrivent en cascade (200 + 70 ms).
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
        eyebrow: l10n.asstModeNew,
        uppercaseEyebrow: false,
        titleMaxLines: 2,
        maxWidth: AppDimensions.asstDialogMaxWidth,
        spreadActions: true,
        title: tone == AssistantLeaveTone.lost
            ? l10n.asstLeaveLostTitle
            : l10n.asstLeaveTitle,
        leading: AssistantPulseRing(
          color: ink,
          delay: AppMotion.alertRingDelay,
          borderRadius: AppRadius.brMd,
          child: AssistantLeaveBadge(
            icon: glyph,
            ink: ink,
            spinning: tone == AssistantLeaveTone.saving,
          ),
        ),
        onClose: () => close(false),
        onSubmit: () => close(false),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            cascade(Text(lead, style: text)),
            const SizedBox(height: AppSpacing.md),
            cascade(
              AssistantLeaveSummaryCard(
                summary: summary,
                pill: pill,
                ink: ink,
                lost: tone == AssistantLeaveTone.lost ? lost : const [],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (tone == AssistantLeaveTone.lost)
              cascade(
                AssistantLeaveLine(
                  icon: saveFailed
                      ? Icons.sync_rounded
                      : Icons.person_outline_rounded,
                  tint: AppColors.bleuArdoise,
                  child: Text(
                    saveFailed
                        ? l10n.asstLeaveLostFailedHint
                        : l10n.asstLeaveLostNoDraftHint,
                    style: text,
                  ),
                ),
              )
            else
              cascade(
                AssistantLeaveLine(
                  icon: Icons.edit_outlined,
                  tint: AppColors.bleuArdoise,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: l10n.asstLeaveWhereLead),
                        TextSpan(
                          text: l10n.asstLeaveWherePath,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    style: text,
                  ),
                ),
              ),
            if (tone != AssistantLeaveTone.lost)
              cascade(
                AssistantLeaveLine(
                  icon: Icons.people_outline_rounded,
                  tint: AppColors.asstStepTarget,
                  child: Text(l10n.asstLeaveHeadcount, style: text),
                ),
              ),
            // R17 : chaque variante propose aussi de supprimer la saisie.
            const SizedBox(height: AppSpacing.xs),
            cascade(
              AssistantLeaveDiscardBox(
                onDiscard: () =>
                    Navigator.of(context).pop(AssistantLeaveChoice.discard),
              ),
            ),
          ],
        ),
        actions: [
          switch (tone) {
            AssistantLeaveTone.lost => EteeloButton.dangerOutline(
              label: l10n.asstLeaveLostAction,
              icon: Icons.delete_outline_rounded,
              onPressed: () => close(true),
              fullWidth: false,
            ),
            AssistantLeaveTone.saving => EteeloButton.secondary(
              label: l10n.asstLeaveSavingAction,
              onPressed: () => close(true),
              fullWidth: false,
            ),
            AssistantLeaveTone.kept => EteeloButton.secondary(
              label: l10n.asstLeaveKeepAction,
              onPressed: () => close(true),
              fullWidth: false,
            ),
          },
          EteeloButton.primary(
            label: l10n.asstLeaveStay,
            icon: Icons.edit_outlined,
            onPressed: () => close(false),
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}
