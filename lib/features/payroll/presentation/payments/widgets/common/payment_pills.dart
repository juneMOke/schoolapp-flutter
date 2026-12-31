import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La couleur et l'icône d'un état de paiement : le même vocabulaire que les
/// Dépenses.
typedef PaymentLook = ({Color ink, Color soft, IconData icon});

abstract final class PaymentLooks {
  static PaymentLook of(PayrollPaymentStatus status) => switch (status) {
    PayrollPaymentStatus.draft => _tone(
      EtTone.neutral,
      Icons.edit_note_outlined,
    ),
    PayrollPaymentStatus.submitted => _tone(EtTone.warn, Icons.send_outlined),
    PayrollPaymentStatus.approved => (
      ink: AppColors.bleuProfond,
      soft: AppColors.gestureInfoSoft,
      icon: Icons.lock_outline,
    ),
    PayrollPaymentStatus.paid => _tone(EtTone.ok, Icons.check_circle_outline),
    PayrollPaymentStatus.closed => _tone(
      EtTone.neutral,
      Icons.task_alt_outlined,
    ),
    PayrollPaymentStatus.rejected => _tone(
      EtTone.danger,
      Icons.cancel_outlined,
    ),
    PayrollPaymentStatus.cancelled => _tone(EtTone.neutral, Icons.undo_rounded),
    PayrollPaymentStatus.unknown => _tone(
      EtTone.neutral,
      Icons.help_outline_rounded,
    ),
  };

  static PaymentLook ofReview(PayrollReviewStatus review) => switch (review) {
    PayrollReviewStatus.toReview => _tone(
      EtTone.warn,
      Icons.verified_user_outlined,
    ),
    PayrollReviewStatus.conform => _tone(
      EtTone.ok,
      Icons.verified_user_outlined,
    ),
    PayrollReviewStatus.flagged => _tone(
      EtTone.danger,
      Icons.warning_amber_rounded,
    ),
    PayrollReviewStatus.unknown => _tone(
      EtTone.neutral,
      Icons.help_outline_rounded,
    ),
  };

  static PaymentLook _tone(EtTone tone, IconData icon) =>
      (ink: tone.strong, soft: tone.soft, icon: icon);
}

/// L'état d'un paiement, puis sa vérification si c'est une déclaration.
class PaymentPills extends StatelessWidget {
  final PayrollPaymentEntry entry;

  /// « Validé · à verser » plutôt que « À verser » (page du paiement).
  final bool long;
  final bool sending;

  const PaymentPills({
    super.key,
    required this.entry,
    this.long = false,
    this.sending = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = PaymentLooks.of(entry.status);
    final review = entry.review;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // L'état éclot quand il change (M4).
        EtRiseIn(
          key: ValueKey(entry.status),
          offset: Offset.zero,
          fromScale: AppDimensions.motionBloomFrom,
          child: EteeloTonePill(
            icon: look.icon,
            label: PayrollPaymentLabels.status(l10n, entry.status, long: long),
            ink: look.ink,
            soft: look.soft,
          ),
        ),
        if (review != null)
          _pill(
            PaymentLooks.ofReview(review),
            PayrollPaymentLabels.review(l10n, review),
          ),
        if (sending || entry.payment?.pendingGesture != null)
          _pill(
            PaymentLooks._tone(EtTone.info, Icons.cloud_upload_outlined),
            l10n.payrollPaymentsStateSending,
          )
        else if (entry.payment?.lastRefusal != null)
          _pill(
            PaymentLooks._tone(EtTone.danger, Icons.error_outline),
            l10n.payrollPaymentsStateSendFailed,
          ),
      ],
    );
  }

  static Widget _pill(PaymentLook look, String label) => EteeloTonePill(
    icon: look.icon,
    label: label,
    ink: look.ink,
    soft: look.soft,
  );
}
