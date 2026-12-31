import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Abandonner ce paiement ? » : rien n'est encore enregistré.
class WizardLeavePopin extends StatelessWidget {
  final String title;

  const WizardLeavePopin({super.key, required this.title});

  static Future<bool> ask(
    BuildContext context, {
    required String title,
  }) async =>
      await showKubaPopin<bool>(context, WizardLeavePopin(title: title)) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.payrollPaymentsTitle,
      title: title,
      width: AppDimensions.payReasonWidth,
      body: Text(
        l10n.payrollWizardLeaveBody,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
      actions: [
        KubaButton(
          label: l10n.payrollWizardStay,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: l10n.payrollWizardLeave,
          icon: Icons.close_rounded,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
