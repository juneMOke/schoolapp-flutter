import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Abandonner cet encaissement ? » (R11, maquette 22). Rend `true` pour
/// quitter.
Future<bool> showCollectAbandonDialog(BuildContext context) async =>
    await EteeloCardDialog.show<bool>(context, const _AbandonDialog()) ?? false;

class _AbandonDialog extends StatelessWidget {
  const _AbandonDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloCardDialog(
      eyebrow: l10n.finCollectInProgress,
      uppercaseEyebrow: false,
      title: l10n.finCollectAbandonTitle,
      body: Text(
        l10n.finCollectAbandonBody,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      actions: [
        EteeloButton.secondary(
          label: l10n.finCollectAbandonStay,
          fullWidth: false,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        EteeloButton.danger(
          label: l10n.finCollectAbandonLeave,
          fullWidth: false,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
