import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_compare_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le serveur a refusé le dernier geste, ou le paiement lui-même : pourquoi,
/// et de quoi comparer si les montants ont changé.
class PaymentRefusalNotice extends StatelessWidget {
  final PayrollPayment payment;
  final VoidCallback onCompare;

  const PaymentRefusalNotice({
    super.key,
    required this.payment,
    required this.onCompare,
  });

  /// Le code à montrer ; `null` : rien n'a été refusé depuis. Un geste
  /// accepté après un refus l'efface.
  static (bool, String?) refusalOf(PayrollPayment payment) {
    final last = payment.gestures.lastOrNull;
    if (last != null && last.isRefused) return (true, last.syncErrorCode);
    return (payment.syncState == RecordSyncState.failed, payment.syncErrorCode);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (_, code) = refusalOf(payment);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.gestureDangerSoft,
          borderRadius: AppRadius.brLg,
          border: Border.all(color: AppColors.feeStatusDueBorder),
        ),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: [
            Text(
              l10n.payrollPaymentsRefusedTitle(
                PayrollPaymentLabels.code(l10n, code),
              ),
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (PaymentComparePopin.staleOf(payment) != null)
              KubaButton(
                label: l10n.payrollPaymentsCompareOpen,
                icon: Icons.compare_arrows_rounded,
                tone: KubaButtonTone.outline,
                height: AppDimensions.minTouchTarget,
                onPressed: onCompare,
              ),
          ],
        ),
      ),
    );
  }
}
