import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payout_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_choice.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_proofs.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/payout/payout_editor.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_choice_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce qu'un assistant sait du circuit : ce qui est ouvert, et le plafond.
class WizardApprovalRules {
  final PayrollPaymentSettings settings;
  final String currency;
  final bool canAsk;
  final bool canDeclare;

  /// Sans réseau, un mois pas encore verrouillé ne se déclare pas.
  final bool declareNeedsNetwork;
  final int usedInCents;
  final int? limitInCents;
  final PayrollPaymentRule? blocker;

  const WizardApprovalRules({
    required this.settings,
    required this.currency,
    required this.canAsk,
    required this.canDeclare,
    required this.declareNeedsNetwork,
    required this.usedInCents,
    required this.limitInCents,
    required this.blocker,
  });
}

/// « Comment ce paiement est-il approuvé ? » : les deux circuits, puis ce que
/// demande une déclaration.
class WizardApproval extends StatefulWidget {
  final PayrollApprovalChoice choice;
  final WizardApprovalRules rules;
  final ValueChanged<PayrollApprovalChoice> onChanged;

  /// Un arriéré ne se dit pas « déjà payé », et ses preuves sont ailleurs.
  final bool arrear;
  final String today;
  final String Function(String staffMemberId) nameOf;

  const WizardApproval({
    super.key,
    required this.choice,
    required this.rules,
    required this.onChanged,
    required this.today,
    required this.nameOf,
    this.arrear = false,
  });

  @override
  State<WizardApproval> createState() => _WizardApprovalState();
}

class _WizardApprovalState extends State<WizardApproval> {
  late final _note = TextEditingController(text: widget.choice.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  PayrollApprovalChoice get _choice => widget.choice;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rules = widget.rules;
    return ResultsPanel(
      icon: Icons.approval_outlined,
      tone: AppColors.terreCuite,
      toneSoft: AppColors.terreCuiteSoft,
      title: widget.arrear
          ? l10n.payrollWizardCircuitArrear
          : l10n.payrollWizardCircuitTitle,
      subtitle: rules.canDeclare ? l10n.payrollWizardCircuitHint : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          WizardChoices(
            children: [
              if (rules.canAsk)
                WizardChoice(
                  icon: Icons.send_outlined,
                  title: l10n.payrollWizardAsk,
                  hint: widget.arrear
                      ? l10n.payrollWizardAskArrearHint
                      : l10n.payrollWizardAskHint,
                  selected: !_choice.declared,
                  onTap: () =>
                      widget.onChanged(_choice.copyWith(declared: false)),
                ),
              if (rules.canDeclare)
                WizardChoice(
                  icon: Icons.receipt_long_outlined,
                  tone: AppColors.terreCuiteInk,
                  title: l10n.payrollWizardDeclare,
                  hint: rules.declareNeedsNetwork
                      ? l10n.payrollWizardDeclareOffline
                      : l10n.payrollWizardDeclareHint,
                  selected: _choice.declared,
                  onTap: rules.declareNeedsNetwork
                      ? null
                      : () =>
                            widget.onChanged(_choice.copyWith(declared: true)),
                ),
            ],
          ),
          if (_choice.declared) ..._declaration(l10n),
        ],
      ),
    );
  }

  List<Widget> _declaration(AppLocalizations l10n) {
    final rules = widget.rules;
    final limit = rules.limitInCents;
    return [
      _labelled(
        '${l10n.payrollWizardMethod} *',
        PayrollChoiceChips<String>(
          values: [
            for (final method in rules.settings.activeApprovalMethods)
              method.code,
          ],
          selected: _choice.methodCode,
          label: (code) => rules.settings.activeApprovalMethods
              .firstWhere((method) => method.code == code)
              .label,
          onSelected: (code) =>
              widget.onChanged(_choice.copyWith(methodCode: code)),
        ),
      ),
      if (limit != null)
        Text(
          l10n.payrollWizardLimit(
            PayrollPaymentLabels.money(rules.usedInCents, rules.currency),
            PayrollPaymentLabels.money(limit, rules.currency),
          ),
          style: AppTypography.bodySmall.copyWith(
            color: rules.blocker == PayrollPaymentRule.declarationLimitExceeded
                ? AppColors.error
                : AppColors.textSecondary,
          ),
        ),
      if (!widget.arrear) ..._alreadyPaid(l10n),
      EteeloTextInput(
        controller: _note,
        label: l10n.payrollWizardNote,
        placeholder: l10n.payrollWizardNoteHint,
        minLines: 1,
        maxLines: 3,
        onChanged: (text) => widget.onChanged(_choice.copyWith(note: text)),
      ),
      if (!widget.arrear)
        WizardProofs(
          proofs: _choice.proofs,
          required: rules.settings.declarationProofRequired,
          onChanged: (List<CapturedDocument> proofs) =>
              widget.onChanged(_choice.copyWith(proofs: proofs)),
        ),
      if (rules.blocker case final blocker?)
        Semantics(
          liveRegion: true,
          child: Text(
            PayrollPaymentLabels.rule(l10n, blocker),
            style: AppTypography.bodyMedium.copyWith(
              color: AppColors.gestureWarn,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
    ];
  }

  List<Widget> _alreadyPaid(AppLocalizations l10n) {
    final day = _choice.paidOn ?? widget.today;
    return [
      _labelled(
        l10n.payrollWizardAlreadyPaid,
        WizardChoices(
          children: [
            WizardChoice(
              icon: Icons.schedule_rounded,
              title: l10n.payrollWizardNotYet,
              hint: l10n.payrollWizardNotYetHint,
              selected: !_choice.alreadyPaid,
              onTap: () =>
                  widget.onChanged(_choice.copyWith(alreadyPaid: false)),
            ),
            WizardChoice(
              icon: Icons.check_circle_outline,
              tone: AppColors.terreCuiteInk,
              title: l10n.payrollWizardYesPaid,
              hint: l10n.payrollWizardYesPaidHint,
              selected: _choice.alreadyPaid,
              onTap: () =>
                  widget.onChanged(_choice.copyWith(alreadyPaid: true)),
            ),
          ],
        ),
      ),
      if (_choice.alreadyPaid) ...[
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: AppDimensions.payWizardSearch,
            child: EteeloDateInput(
              label: l10n.payrollWizardPaidOn,
              value: DateTime.parse(day),
              lastDate: DateTime.parse(widget.today),
              onChanged: (date) {
                final picked = date == null
                    ? null
                    : SchoolDayCalendar.dayOf(date);
                widget.onChanged(
                  _choice.copyWith(
                    paidOn: () => picked == widget.today ? null : picked,
                  ),
                );
              },
            ),
          ),
        ),
        PayoutEditor(
          plan: _choice.payouts,
          currency: widget.rules.currency,
          nameOf: widget.nameOf,
          onChanged: (PayrollPayoutPlan plan) =>
              widget.onChanged(_choice.copyWith(payouts: plan)),
        ),
      ],
    ];
  }

  Widget _labelled(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Text(
        label,
        style: AppTypography.labelLarge.copyWith(
          color: AppColors.financeInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      child,
    ],
  );
}
