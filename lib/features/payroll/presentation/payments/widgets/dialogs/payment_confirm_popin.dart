import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un geste va faire, ligne par ligne, avant de le confirmer
/// (supprimer, annuler une déclaration).
class PaymentConfirmPopin extends StatelessWidget {
  final String overtitle;
  final String title;
  final List<(IconData, String)> effects;
  final String confirm;
  final IconData icon;

  const PaymentConfirmPopin({
    super.key,
    required this.overtitle,
    required this.title,
    required this.effects,
    required this.confirm,
    required this.icon,
  });

  static Future<bool> show(
    BuildContext context,
    PaymentConfirmPopin popin,
  ) async => await showKubaPopin<bool>(context, popin) ?? false;

  @override
  Widget build(BuildContext context) {
    void yes() => Navigator.of(context).pop(true);
    return KubaPopin(
      overtitle: overtitle,
      title: title,
      width: AppDimensions.payReasonWidth,
      onSubmit: yes,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          for (final (icon, text) in effects)
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: const BoxDecoration(
                color: AppColors.surfaceRaised,
                borderRadius: AppRadius.brMd,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.gestureWarn, size: AppSpacing.xl),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      text,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        KubaButton(
          label: AppLocalizations.of(context)!.payrollPaymentsKeep,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        KubaButton(
          label: confirm,
          icon: icon,
          tone: KubaButtonTone.danger,
          onPressed: yes,
        ),
      ],
    );
  }
}
