import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Popin de sortie d'une inscription en cours, en modale carte de
/// l'application ([EteeloCardDialog]) : ce qui est gardé, puis où retrouver
/// le dossier (statut « En cours »). Rend `true` pour quitter.
class EnrollmentExitDialog extends StatelessWidget {
  const EnrollmentExitDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await EteeloCardDialog.show<bool>(
        context,
        const EnrollmentExitDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool leave) => Navigator.of(context).pop(leave);
    return EteeloCardDialog(
      eyebrow: l10n.wizardExitEyebrow,
      title: l10n.wizardExitConfirmTitle,
      onClose: () => close(false),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.wizardExitKeptMessage,
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _Hint(
            icon: Icons.manage_search_rounded,
            text: l10n.wizardExitFindHint(l10n.enrollmentStatusInProgress),
          ),
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.wizardExitStayAction,
          onPressed: () => close(false),
          fullWidth: false,
        ),
        EteeloButton.danger(
          label: l10n.wizardExitConfirmAction,
          icon: Icons.logout_rounded,
          onPressed: () => close(true),
          fullWidth: false,
        ),
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Hint({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.surfaceAlt,
      borderRadius: AppRadius.brMd,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.bleuArdoise),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
