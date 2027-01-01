import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_parts.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les preuves d'une déclaration ; toucher en ouvre une.
class PaymentProofs extends StatelessWidget {
  final List<PayrollPaymentProof> proofs;
  final ValueChanged<PayrollPaymentProof> onOpen;
  final VoidCallback? onAdd;

  const PaymentProofs({
    super.key,
    required this.proofs,
    required this.onOpen,
    this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        Text(
          l10n.payrollPaymentsProofs,
          style: AppTypography.labelLarge.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final (index, proof) in proofs.indexed)
              _tile(l10n, proof, index + 1),
            if (onAdd != null)
              EteeloDashedContainer(
                backgroundColor: AppColors.surfaceAlt,
                borderColor: AppColors.borderStrong,
                borderRadius: AppRadius.brMd,
                padding: EdgeInsets.zero,
                child: PaymentProofTile(
                  onTap: onAdd,
                  icon: Icons.add_rounded,
                  label: l10n.payrollPaymentsProofAdd,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tile(AppLocalizations l10n, PayrollPaymentProof proof, int number) {
    final refused = proof.isRefused;
    return Tooltip(
      message: refused
          ? PayrollPaymentLabels.code(l10n, proof.syncErrorCode)
          : l10n.payrollPaymentsProofOpen(number),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brMd,
          border: Border.all(
            color: refused ? AppColors.error : AppColors.border,
          ),
        ),
        child: PaymentProofTile(
          onTap: refused ? null : () => onOpen(proof),
          icon: refused
              ? Icons.error_outline
              : proof.contentType.contains('pdf')
              ? Icons.picture_as_pdf_outlined
              : Icons.image_outlined,
          label: refused
              ? l10n.payrollPaymentsProofRefused
              : proof.syncState == RecordSyncState.pending
              ? l10n.payrollPaymentsAgentPending
              : proof.fileName ?? '$number',
          ink: refused ? AppColors.error : AppColors.bleuArdoise,
        ),
      ),
    );
  }
}

/// Le carré d'une preuve, ou celui qui en ajoute une.
class PaymentProofTile extends StatelessWidget {
  final VoidCallback? onTap;
  final IconData icon;
  final String label;
  final Color ink;

  const PaymentProofTile({
    super.key,
    required this.onTap,
    required this.icon,
    required this.label,
    this.ink = AppColors.bleuArdoise,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surfaceAlt,
    borderRadius: AppRadius.brMd,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: AppDimensions.payProofTile,
        constraints: const BoxConstraints(
          minHeight: AppDimensions.payProofTile,
        ),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: ink),
            const SizedBox(height: AppSpacing.xs),
            Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSmall.copyWith(color: ink),
            ),
          ],
        ),
      ),
    ),
  );
}
