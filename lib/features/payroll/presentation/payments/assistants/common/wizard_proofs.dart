import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/capture/document_capture_policy.dart';
import 'package:school_app_flutter/core/components/capture/document_capture_flow.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_checks.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_proofs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les preuves jointes dans un assistant : elles ne partent qu'avec l'envoi.
class WizardProofs extends StatelessWidget {
  final List<CapturedDocument> proofs;
  final bool required;
  final ValueChanged<List<CapturedDocument>> onChanged;

  /// Sans titre quand la carte qui les porte le dit déjà.
  final bool titled;

  const WizardProofs({
    super.key,
    required this.proofs,
    required this.required,
    required this.onChanged,
    this.titled = true,
  });

  Future<void> _add(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final document = await getIt<DocumentCaptureFlow>().run(
      context,
      title: l10n.payrollPaymentsProofAddTitle,
      policy: DocumentCapturePolicy.expenseAttachment,
    );
    if (document == null || !context.mounted) return;
    final next = [...proofs, document];
    final rule = PayrollPaymentChecks.proofsRule(next, required: true);
    if (rule != null) {
      AppSnackBar.showError(context, PayrollPaymentLabels.rule(l10n, rule));
      return;
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        if (titled)
          Text(
            required
                ? l10n.payrollWizardProofRequired
                : l10n.payrollWizardProofOptional,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (index, proof) in proofs.indexed)
              Tooltip(
                message: l10n.payrollWizardProofRemove(index + 1),
                child: PaymentProofTile(
                  onTap: () => onChanged([...proofs]..removeAt(index)),
                  icon: Icons.close_rounded,
                  label: proof.fileName ?? '${index + 1}',
                ),
              ),
            KubaButton(
              label: l10n.payrollPaymentsProofAddTitle,
              icon: Icons.add_a_photo_outlined,
              tone: KubaButtonTone.outline,
              height: AppDimensions.minTouchTarget,
              onPressed: () => _add(context),
            ),
          ],
        ),
      ],
    );
  }
}
