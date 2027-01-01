import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_gestures.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_declaration_steps.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_proofs.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le circuit « déclaration » (R15) : l'accord du promoteur, le versement, la
/// vérification ; puis l'accord reçu, les preuves et la note.
class PaymentDeclarationCard extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PaymentGestures gestures;
  final ValueChanged<PayrollPaymentProof> onOpenProof;

  const PaymentDeclarationCard({
    super.key,
    required this.entry,
    required this.gestures,
    required this.onOpenProof,
  });

  PaymentLook get _look {
    if (entry.status == PayrollPaymentStatus.cancelled) {
      return PaymentLooks.of(entry.status);
    }
    final review = entry.review ?? PayrollReviewStatus.toReview;
    return review == PayrollReviewStatus.toReview && !entry.isPaid
        ? PaymentLooks.of(PayrollPaymentStatus.approved)
        : PaymentLooks.ofReview(review);
  }

  (String, String?) _texts(AppLocalizations l10n) {
    final payment = entry.payment!;
    if (entry.status == PayrollPaymentStatus.cancelled) {
      return (
        payment.declaration?.alreadyPaid ?? false
            ? l10n.payrollPaymentsDeclCancelledPaid
            : l10n.payrollPaymentsDeclCancelled,
        null,
      );
    }
    final flag = payment.flag;
    final author = PaymentSteps.gestureOf(
      payment,
      PayrollPaymentGestureKind.declare,
    )?.authorName;
    return switch (entry.review) {
      PayrollReviewStatus.conform => (l10n.payrollPaymentsDeclConform, null),
      PayrollReviewStatus.flagged => (
        l10n.payrollPaymentsDeclFlagged,
        flag == null
            ? null
            : l10n.payrollPaymentsReason(
                [flag.label ?? flag.code, ?flag.note].join(' · '),
              ),
      ),
      _ when entry.isPaid => (
        l10n.payrollPaymentsDeclToReview,
        author == null || author.isEmpty
            ? null
            : l10n.payrollPaymentsDeclPaidBy(author),
      ),
      _ => (l10n.payrollPaymentsDeclReady, l10n.payrollPaymentsDeclReadyHint),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (title, hint) = _texts(l10n);
    return PaymentCard(
      look: _look,
      title: title,
      badge: EteeloTonePill(
        icon: Icons.receipt_long_outlined,
        label: l10n.payrollPaymentsDeclBadge,
        ink: AppColors.terreCuiteInk,
        soft: AppColors.terreCuiteSoft,
      ),
      hints: [?hint],
      hintInk: entry.review == PayrollReviewStatus.flagged
          ? AppColors.error
          : AppColors.textSecondary,
      actions: PaymentGestureButtons(entry: entry, gestures: gestures),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PaymentDeclarationSteps(entry: entry),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: _details(l10n, entry.payment!),
          ),
        ],
      ),
    );
  }

  Widget _details(AppLocalizations l10n, PayrollPayment payment) {
    final declaration = payment.declaration;
    final canAdd =
        gestures.gate(PayrollPaymentAction.addProof) ==
        PayrollActionGate.allowed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            if (declaration != null)
              EteeloTonePill(
                icon: Icons.chat_bubble_outline_rounded,
                label: l10n.payrollPaymentsDeclMethod(
                  declaration.approvalMethodLabel ??
                      declaration.approvalMethodCode,
                ),
                ink: AppColors.terreCuiteInk,
                soft: AppColors.terreCuiteSoft,
                maxLines: 2,
              ),
            if (payment.proofs.isEmpty)
              EteeloTonePill(
                icon: Icons.image_not_supported_outlined,
                label: l10n.payrollPaymentsNoProof,
                ink: AppColors.gestureWarn,
                soft: AppColors.gestureWarnSoft,
              ),
          ],
        ),
        if (declaration?.note case final note? when note.trim().isNotEmpty)
          Text(
            l10n.payrollPaymentsNote(note.trim()),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        if (payment.proofs.isNotEmpty || canAdd)
          PaymentProofs(
            proofs: payment.proofs,
            onOpen: onOpenProof,
            onAdd: canAdd
                ? () => gestures.run(PayrollPaymentAction.addProof)
                : null,
          ),
      ],
    );
  }
}
