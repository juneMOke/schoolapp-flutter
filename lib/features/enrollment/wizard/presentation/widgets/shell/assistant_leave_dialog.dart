import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois tons de la sortie (R16) : brouillon gardé, en cours
/// d'enregistrement, ou rien de gardé.
enum AssistantLeaveTone { kept, saving, lost }

/// La fenêtre « Quitter l'inscription ? ». Rend `true` pour quitter.
class AssistantLeaveDialog extends StatelessWidget {
  final AssistantLeaveTone tone;

  /// Ce qui sera perdu (ton [AssistantLeaveTone.lost]).
  final List<String> lost;

  /// Le brouillon a échoué (et non : il n'est pas encore né).
  final bool saveFailed;

  const AssistantLeaveDialog({
    super.key,
    required this.tone,
    this.lost = const [],
    this.saveFailed = false,
  });

  static Future<bool> show(
    BuildContext context, {
    required AssistantLeaveTone tone,
    List<String> lost = const [],
    bool saveFailed = false,
  }) async =>
      await EteeloCardDialog.show<bool>(
        context,
        AssistantLeaveDialog(tone: tone, lost: lost, saveFailed: saveFailed),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool leave) => Navigator.of(context).pop(leave);
    final stay = EteeloButton.ghost(
      label: l10n.asstLeaveStay,
      onPressed: () => close(false),
    );
    final (title, body, leave) = switch (tone) {
      AssistantLeaveTone.kept => (
        l10n.asstLeaveTitle,
        _Paragraphs([
          (l10n.asstLeaveKept, AppColors.success),
          (l10n.asstLeaveWhere, null),
          (l10n.asstLeaveHeadcount, null),
        ]),
        EteeloButton.secondary(
          label: l10n.asstLeaveKeepAction,
          icon: Icons.logout_rounded,
          onPressed: () => close(true),
        ),
      ),
      AssistantLeaveTone.saving => (
        l10n.asstLeaveTitle,
        _Paragraphs([
          (l10n.asstLeaveSaving, AppColors.warning),
          (l10n.asstLeaveHeadcount, null),
        ]),
        EteeloButton.secondary(
          label: l10n.asstLeaveSavingAction,
          icon: Icons.logout_rounded,
          onPressed: () => close(true),
        ),
      ),
      AssistantLeaveTone.lost => (
        l10n.asstLeaveLostTitle,
        _Paragraphs([
          (
            saveFailed ? l10n.asstLeaveLostFailed : l10n.asstLeaveLostNoDraft,
            AppColors.error,
          ),
          if (lost.isNotEmpty)
            ('${l10n.asstLeaveLostWill} ${lost.join(', ')}', null),
        ]),
        EteeloButton.danger(
          label: l10n.asstLeaveLostAction,
          icon: Icons.delete_outline_rounded,
          onPressed: () => close(true),
        ),
      ),
    };
    return EteeloCardDialog(
      eyebrow: l10n.asstModeNew,
      title: title,
      onClose: () => close(false),
      body: body,
      actions: [stay, leave],
    );
  }
}

class _Paragraphs extends StatelessWidget {
  final List<(String, Color?)> lines;

  const _Paragraphs(this.lines);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (text, ink) in lines)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(
              color: ink ?? AppColors.textSecondary,
              fontWeight: ink == null ? null : FontWeight.w600,
            ),
          ),
        ),
    ],
  );
}
