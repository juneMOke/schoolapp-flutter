import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre étapes du circuit « validation », leur trait et leurs dates
/// (sans date au téléphone).
class PaymentSteps extends StatelessWidget {
  final PayrollPaymentEntry entry;

  const PaymentSteps({super.key, required this.entry});

  /// Le dernier geste de cette nature, hors refus.
  static PayrollPaymentGesture? gestureOf(
    PayrollPayment payment,
    PayrollPaymentGestureKind kind,
  ) => payment.gestures.where((g) => g.kind == kind && !g.isRefused).lastOrNull;

  int get _done => switch (entry.status) {
    PayrollPaymentStatus.submitted || PayrollPaymentStatus.rejected => 2,
    PayrollPaymentStatus.approved => 3,
    PayrollPaymentStatus.paid || PayrollPaymentStatus.closed => 4,
    _ => 1,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final payment = entry.payment!;
    String? at(PayrollPaymentGestureKind kind) {
      final gesture = gestureOf(payment, kind);
      // Une décision sans accusé n'a pas encore eu lieu.
      return gesture == null || (gesture.isInFlight && gesture.needsReceipt)
          ? null
          : PayrollPaymentLabels.moment(context, gesture.at);
    }

    final rejected = entry.status == PayrollPaymentStatus.rejected;
    final done = _done;
    final steps = [
      (
        l10n.payrollPaymentsStepPrepared,
        PayrollPaymentLabels.moment(
          context,
          payment.gestures.firstOrNull?.at ?? payment.clientUpdatedAt,
        ),
        Icons.edit_outlined,
      ),
      (
        l10n.payrollPaymentsStepSubmitted,
        done >= 2 ? at(PayrollPaymentGestureKind.submit) : null,
        Icons.send_outlined,
      ),
      rejected
          ? (
              l10n.payrollPaymentsStepRejected,
              at(PayrollPaymentGestureKind.reject),
              Icons.close_rounded,
            )
          : (
              l10n.payrollPaymentsStepApproved,
              done >= 3 ? at(PayrollPaymentGestureKind.approve) : null,
              Icons.lock_outline,
            ),
      (
        entry.status == PayrollPaymentStatus.closed
            ? l10n.payrollPaymentsStateClosed
            : l10n.payrollPaymentsStepPaid,
        done >= 4 ? PayrollPaymentLabels.day(context, entry.day) : null,
        Icons.payments_outlined,
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) => Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.lg,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, (label, date, icon)) in steps.indexed)
              Expanded(
                child: _Step(
                  label: label,
                  date: box.maxWidth < AppBreakpoints.dataTableCardsMax
                      ? null
                      : date ?? PayrollPaymentLabels.none,
                  icon: icon,
                  done: index < done,
                  current: index == done,
                  failed: rejected && index == 2,
                  first: index == 0,
                  last: index == steps.length - 1,
                  nextDone: index + 1 < done,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String label;
  final String? date;
  final IconData icon;
  final bool done;
  final bool current;
  final bool failed;
  final bool first;
  final bool last;
  final bool nextDone;

  const _Step({
    required this.label,
    required this.date,
    required this.icon,
    required this.done,
    required this.current,
    required this.failed,
    required this.first,
    required this.last,
    required this.nextDone,
  });

  @override
  Widget build(BuildContext context) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.emphasis;
    final (Color fill, Color ink) = failed
        ? (AppColors.error, AppColors.textOnDark)
        : done
        ? (AppColors.gestureOk, AppColors.textOnDark)
        : current
        ? (AppColors.orDoux, AppColors.bleuProfond)
        : (AppColors.gestureNeutralSoft, AppColors.gestureNeutral);
    Widget line({required bool shown, required bool on}) => Expanded(
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.outCurve,
        height: AppDimensions.payStepLine,
        color: !shown
            ? Colors.transparent
            : on
            ? AppColors.gestureOk
            : AppColors.border,
      ),
    );
    return MergeSemantics(
      child: Column(
        children: [
          Row(
            children: [
              line(shown: !first, on: done),
              AnimatedContainer(
                duration: duration,
                width: AppDimensions.payStepDot,
                height: AppDimensions.payStepDot,
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: Icon(
                  done && !failed ? Icons.check_rounded : icon,
                  size: AppDimensions.payKindIcon,
                  color: ink,
                ),
              ),
              line(shown: !last, on: nextDone),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTypography.labelMedium.copyWith(
              color: failed
                  ? AppColors.error
                  : done
                  ? AppColors.gestureOk
                  : current
                  ? AppColors.financeInk
                  : AppColors.textMutedAa,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (date case final date?)
            Text(
              date,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
        ],
      ),
    );
  }
}
