import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// À quel paiement en vigueur rattacher de l'argent déjà remis (§8). Rend le
/// paiement choisi.
class PaymentReattachPopin extends StatelessWidget {
  /// « NOM Prénom · 120,00 $ ».
  final String money;
  final List<PayrollPaymentEntry> candidates;

  const PaymentReattachPopin({
    super.key,
    required this.money,
    required this.candidates,
  });

  static Future<PayrollPayment?> show(
    BuildContext context,
    PaymentReattachPopin popin,
  ) => showKubaPopin<PayrollPayment>(context, popin);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.payrollPaymentsReattachTitle,
      title: money,
      width: AppDimensions.payReasonWidth,
      body: candidates.isEmpty
          ? Text(
              l10n.payrollPaymentsReattachNone,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Material(
              color: AppColors.surfaceRaised,
              borderRadius: AppRadius.brLg,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final entry in candidates)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      onTap: () => Navigator.of(context).pop(entry.payment),
                      title: Text(PayrollPaymentLabels.title(context, entry)),
                      subtitle: Text(
                        '${PayrollPaymentLabels.reference(l10n, entry)} · '
                        '${PayrollPaymentLabels.money(entry.amountInCents, entry.currency)}',
                      ),
                      trailing: const Icon(Icons.link_rounded),
                    ),
                ],
              ),
            ),
      actions: [
        KubaButton(
          label: l10n.payrollPaymentsClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
