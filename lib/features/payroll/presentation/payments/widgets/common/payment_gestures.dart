import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que l'on peut faire d'un paiement, et comment le faire. Les boutons de
/// RH · Paie et ceux des Dépenses lisent le même objet.
class PaymentGestures {
  final PayrollActionGate Function(PayrollPaymentAction action) gate;
  final void Function(PayrollPaymentAction action) run;

  const PaymentGestures({required this.gate, required this.run});

  /// Le bouton se voit : il s'applique, et le compte en a le droit.
  bool shows(PayrollPaymentAction action) => switch (gate(action)) {
    PayrollActionGate.notApplicable || PayrollActionGate.forbidden => false,
    _ => true,
  };
}

/// Les boutons d'un paiement selon son état et les droits. Un geste retenu par
/// le réseau ou par une réponse attendue se grise et dit pourquoi ; sans aucun
/// geste, une pastille dit qui est attendu.
class PaymentGestureButtons extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PaymentGestures gestures;

  /// Seules ces actions se montrent ; `null` : toutes celles de l'état.
  final Set<PayrollPaymentAction>? only;

  const PaymentGestureButtons({
    super.key,
    required this.entry,
    required this.gestures,
    this.only,
  });

  /// Du moins engageant au plus engageant : le geste attendu est à droite.
  static const List<PayrollPaymentAction> _order = [
    PayrollPaymentAction.delete,
    PayrollPaymentAction.withdraw,
    PayrollPaymentAction.close,
    PayrollPaymentAction.saveDraft,
    PayrollPaymentAction.cancelDeclaration,
    PayrollPaymentAction.reject,
    PayrollPaymentAction.reviewFlag,
    PayrollPaymentAction.reviewConform,
    PayrollPaymentAction.correct,
    PayrollPaymentAction.submit,
    PayrollPaymentAction.approve,
    PayrollPaymentAction.disburse,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final shown = [
      for (final action in _order)
        if ((only?.contains(action) ?? true) &&
            // Tout est versé ici : plus rien à enregistrer ni à clore.
            !(entry.status == PayrollPaymentStatus.paid &&
                (action == PayrollPaymentAction.disburse ||
                    action == PayrollPaymentAction.close)) &&
            gestures.shows(action))
          action,
    ];
    if (shown.isEmpty) return _waiting(l10n) ?? const SizedBox.shrink();
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      alignment: compact ? WrapAlignment.start : WrapAlignment.end,
      children: [for (final action in shown) _button(l10n, action, shown)],
    );
  }

  Widget _button(
    AppLocalizations l10n,
    PayrollPaymentAction action,
    List<PayrollPaymentAction> shown,
  ) {
    final (label, icon) = _look(l10n, action);
    final gate = gestures.gate(action);
    final reason = PayrollPaymentLabels.gate(l10n, gate);
    final button = KubaButton(
      label: label,
      icon: icon,
      tone: action == shown.last && _isPrimary(action)
          ? KubaButtonTone.primary
          : KubaButtonTone.outline,
      quietWhenDisabled: true,
      fadedWhenDisabled: true,
      height: AppDimensions.minTouchTarget,
      onPressed: gate == PayrollActionGate.allowed
          ? () => gestures.run(action)
          : null,
    );
    return reason == null ? button : Tooltip(message: reason, child: button);
  }

  static bool _isPrimary(PayrollPaymentAction action) => switch (action) {
    PayrollPaymentAction.delete ||
    PayrollPaymentAction.withdraw ||
    PayrollPaymentAction.close ||
    PayrollPaymentAction.cancelDeclaration ||
    PayrollPaymentAction.reviewFlag => false,
    _ => true,
  };

  (String, IconData) _look(
    AppLocalizations l10n,
    PayrollPaymentAction action,
  ) => switch (action) {
    PayrollPaymentAction.delete => (
      l10n.payrollPaymentsActionDelete,
      Icons.delete_outline_rounded,
    ),
    PayrollPaymentAction.withdraw => (
      l10n.payrollPaymentsActionWithdraw,
      Icons.undo_rounded,
    ),
    PayrollPaymentAction.close => (
      l10n.payrollPaymentsActionClose,
      Icons.task_alt_outlined,
    ),
    PayrollPaymentAction.saveDraft => (
      l10n.payrollPaymentsActionEdit,
      Icons.edit_outlined,
    ),
    PayrollPaymentAction.cancelDeclaration => (
      l10n.payrollPaymentsActionCancelDeclaration,
      Icons.undo_rounded,
    ),
    PayrollPaymentAction.reject => (
      l10n.payrollPaymentsActionReject,
      Icons.cancel_outlined,
    ),
    PayrollPaymentAction.reviewFlag => (
      entry.review == PayrollReviewStatus.flagged
          ? l10n.payrollPaymentsActionFlagEdit
          : l10n.payrollPaymentsActionFlag,
      Icons.warning_amber_rounded,
    ),
    PayrollPaymentAction.reviewConform => (
      l10n.payrollPaymentsActionConform,
      Icons.check_circle_outline,
    ),
    PayrollPaymentAction.correct => (
      l10n.payrollPaymentsActionCorrect,
      Icons.edit_outlined,
    ),
    PayrollPaymentAction.submit => (
      l10n.payrollPaymentsActionSubmit,
      Icons.send_outlined,
    ),
    PayrollPaymentAction.approve => (
      l10n.payrollPaymentsActionApprove,
      Icons.lock_outline,
    ),
    _ => (l10n.payrollPaymentsActionPay, Icons.payments_outlined),
  };

  Widget? _waiting(AppLocalizations l10n) {
    final label = entry.status == PayrollPaymentStatus.submitted
        ? l10n.payrollPaymentsWaitsManagement
        : entry.review == PayrollReviewStatus.toReview
        ? l10n.payrollPaymentsWaitsReview
        : null;
    return label == null
        ? null
        : EteeloTonePill(
            icon: Icons.schedule_rounded,
            label: label,
            ink: AppColors.gestureWarn,
            soft: AppColors.gestureWarnSoft,
          );
  }
}
