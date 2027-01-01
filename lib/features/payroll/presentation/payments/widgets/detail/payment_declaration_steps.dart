import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_steps.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois étapes d'une déclaration : l'accord, le versement, la
/// vérification.
class PaymentDeclarationSteps extends StatelessWidget {
  final PayrollPaymentEntry entry;

  const PaymentDeclarationSteps({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payment = entry.payment!;
    final review = entry.review ?? PayrollReviewStatus.toReview;
    String by(PayrollPaymentGestureKind kind, String fallback) {
      final gesture = PaymentSteps.gestureOf(payment, kind);
      return gesture == null
          ? fallback
          : [
              PayrollPaymentLabels.day(context, gesture.at),
              ?gesture.authorName,
            ].join(' · ');
    }

    final paid = entry.isPaid;
    final steps = [
      _DeclStep(
        title: l10n.payrollPaymentsDeclStepAgreement,
        detail: by(
          PayrollPaymentGestureKind.declare,
          PayrollPaymentLabels.none,
        ),
        look: PaymentLooks.of(PayrollPaymentStatus.paid),
        done: true,
      ),
      _DeclStep(
        title: paid
            ? l10n.payrollPaymentsStatePaid
            : l10n.payrollPaymentsStateApproved,
        detail: paid
            ? PayrollPaymentLabels.day(context, entry.day)
            : l10n.payrollPaymentsDeclByEconome,
        look: PaymentLooks.of(
          paid ? PayrollPaymentStatus.paid : PayrollPaymentStatus.approved,
        ),
        done: paid,
      ),
      _DeclStep(
        title: PayrollPaymentLabels.review(l10n, review),
        detail: review == PayrollReviewStatus.toReview
            ? l10n.payrollPaymentsDeclByManagement
            : by(
                review == PayrollReviewStatus.flagged
                    ? PayrollPaymentGestureKind.reviewFlag
                    : PayrollPaymentGestureKind.reviewConform,
                l10n.payrollPaymentsDeclByManagement,
              ),
        look: PaymentLooks.ofReview(review),
        done: review == PayrollReviewStatus.conform,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < AppBreakpoints.dataTableCardsMax
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: steps,
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 1,
                children: [for (final step in steps) Expanded(child: step)],
              ),
            ),
    );
  }
}

class _DeclStep extends StatelessWidget {
  final String title;
  final String detail;
  final PaymentLook look;
  final bool done;

  const _DeclStep({
    required this.title,
    required this.detail,
    required this.look,
    required this.done,
  });

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ColoredBox(
      color: look.soft,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.payKindSquare,
              height: AppDimensions.payKindSquare,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: done ? look.ink : AppColors.surfaceRaised,
                border: Border.all(color: look.ink, width: 2),
              ),
              child: Icon(
                done ? Icons.check_rounded : look.icon,
                size: AppDimensions.payKindIcon,
                color: done ? AppColors.textOnDark : look.ink,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: AppTypography.labelLarge.copyWith(
                      color: look.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    detail,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
