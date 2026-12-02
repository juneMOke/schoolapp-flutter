import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_card_dialog.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Confirmation de la validation finale d'une inscription, en modale carte
/// de l'application ([EteeloCardDialog]) : en-tête, corps, pied — la même
/// forme que la popin de sortie du parcours. Rend `true` pour valider.
class EnrollmentFinalizeConfirmDialog extends StatelessWidget {
  const EnrollmentFinalizeConfirmDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await EteeloCardDialog.show<bool>(
        context,
        const EnrollmentFinalizeConfirmDialog(),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    void close(bool validate) => Navigator.of(context).pop(validate);
    return EteeloCardDialog(
      eyebrow: l10n.enrollmentFinalizeConfirmEyebrow,
      title: l10n.enrollmentFinalizeConfirmTitle,
      onClose: () => close(false),
      onSubmit: () => close(true),
      body: Text(
        l10n.enrollmentFinalizeConfirmMessage,
        style: AppTypography.bodyMedium.copyWith(color: AppColors.textPrimary),
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.cancel,
          onPressed: () => close(false),
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: l10n.validateEnrollment,
          icon: Icons.check_rounded,
          onPressed: () => close(true),
          fullWidth: false,
        ),
      ],
    );
  }
}
