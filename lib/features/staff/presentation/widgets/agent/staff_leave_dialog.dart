import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que devient une création que l'on quitte.
enum StaffLeaveChoice { keep, discard }

/// « Quitter la création ? » : garder le brouillon, abandonner, ou rester
/// (`null`, comme la croix et Échap).
class StaffLeaveDialog extends StatelessWidget {
  /// Garder cette saisie écraserait un autre brouillon, encore proposé.
  final bool replacesDraft;

  const StaffLeaveDialog({super.key, this.replacesDraft = false});

  static Future<StaffLeaveChoice?> show(
    BuildContext context, {
    bool replacesDraft = false,
  }) => EteeloCardDialog.show<StaffLeaveChoice>(
    context,
    StaffLeaveDialog(replacesDraft: replacesDraft),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close([StaffLeaveChoice? choice]) => Navigator.of(context).pop(choice);
    return EteeloCardDialog(
      eyebrow: l10n.staffAgentNew,
      title: l10n.hrAgentLeaveTitle,
      titleMaxLines: 2,
      spreadActions: true,
      onSubmit: () => close(StaffLeaveChoice.keep),
      body: Text(
        [
          l10n.hrAgentLeaveMessage,
          if (replacesDraft) l10n.hrAgentLeaveReplaces,
        ].join('\n\n'),
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      ),
      actions: [
        EteeloButton.dangerOutline(
          label: l10n.hrAgentLeaveDiscard,
          fullWidth: false,
          onPressed: () => close(StaffLeaveChoice.discard),
        ),
        EteeloButton.secondary(
          label: l10n.hrAgentLeaveStay,
          fullWidth: false,
          onPressed: close,
        ),
        EteeloButton.primary(
          label: l10n.hrAgentLeaveKeep,
          fullWidth: false,
          onPressed: () => close(StaffLeaveChoice.keep),
        ),
      ],
    );
  }
}
