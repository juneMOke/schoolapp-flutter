import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_approval.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_shell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les boutons de la dernière étape d'un paiement : brouillon, puis soumettre
/// ou déclarer selon le circuit choisi.
abstract final class WizardSendActions {
  static List<WizardAction> of(
    AppLocalizations l10n, {
    required WizardApprovalRules rules,
    required PayrollApprovalChoice approval,
    required bool empty,
    required VoidCallback onDraft,
    required VoidCallback onSubmit,
    required VoidCallback onDeclare,
  }) => [
    if (rules.canAsk)
      (
        label: l10n.payrollWizardDraft,
        icon: Icons.save_outlined,
        tone: KubaButtonTone.outline,
        onPressed: empty ? null : onDraft,
      ),
    if (approval.declared)
      (
        label: approval.alreadyPaid
            ? l10n.payrollWizardDeclarePaid
            : l10n.payrollWizardDeclareAction,
        icon: Icons.receipt_long_outlined,
        tone: KubaButtonTone.primary,
        onPressed: empty || rules.blocker != null || rules.declareNeedsNetwork
            ? null
            : onDeclare,
      )
    else if (rules.canAsk)
      (
        label: l10n.payrollWizardSubmit,
        icon: Icons.send_outlined,
        tone: KubaButtonTone.gold,
        onPressed: empty ? null : onSubmit,
      ),
  ];
}
