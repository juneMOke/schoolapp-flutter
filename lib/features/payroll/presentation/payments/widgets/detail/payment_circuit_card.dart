import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_gestures.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le circuit « validation » (R9) : préparé, soumis, validé, versé.
class PaymentCircuitCard extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PaymentGestures gestures;

  const PaymentCircuitCard({
    super.key,
    required this.entry,
    required this.gestures,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payment = entry.payment!;
    final author = PaymentSteps.gestureOf(
      payment,
      PayrollPaymentGestureKind.submit,
    )?.authorName;
    final prepared = author == null || author.isEmpty
        ? null
        : l10n.payrollPaymentsPreparedBy(author);
    String? reason(String? text) =>
        text == null ? null : l10n.payrollPaymentsReason(text);
    final (String title, String? hint) = switch (entry.status) {
      PayrollPaymentStatus.draft => (
        l10n.payrollPaymentsCardDraft,
        l10n.payrollPaymentsCardDraftHint,
      ),
      PayrollPaymentStatus.submitted => (
        l10n.payrollPaymentsCardSubmitted,
        prepared,
      ),
      PayrollPaymentStatus.approved => (
        l10n.payrollPaymentsCardApproved,
        l10n.payrollPaymentsCardApprovedHint(
          '${entry.paidStaffCount}',
          entry.lines.length,
        ),
      ),
      PayrollPaymentStatus.rejected => (
        l10n.payrollPaymentsCardRejected,
        reason(payment.rejectionReason),
      ),
      PayrollPaymentStatus.closed => (
        l10n.payrollPaymentsCardClosed,
        reason(payment.closeReason),
      ),
      PayrollPaymentStatus.paid => (l10n.payrollPaymentsCardPaid, prepared),
      _ => (PayrollPaymentLabels.status(l10n, entry.status), null),
    };
    return PaymentCard(
      look: PaymentLooks.of(entry.status),
      title: title,
      hints: [
        ?hint,
        if (payment.selfApproved) l10n.payrollPaymentsSelfApproved,
      ],
      hintInk: entry.status == PayrollPaymentStatus.rejected
          ? AppColors.error
          : AppColors.textSecondary,
      actions: PaymentGestureButtons(entry: entry, gestures: gestures),
      child: PaymentSteps(entry: entry),
    );
  }
}
