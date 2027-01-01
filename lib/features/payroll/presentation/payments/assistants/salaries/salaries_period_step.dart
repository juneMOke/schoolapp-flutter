import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_agent_picker.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_choice.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 1 : le mois, la devise s'il y en a deux, et les agents.
class SalariesPeriodStep extends StatelessWidget {
  final List<PayrollPayableMonth> months;

  /// `null` : aucun mois ne se paie.
  final PayrollSalariesPlan? plan;
  final PayrollSnapshot snapshot;

  /// Un brouillon repris garde son mois et sa devise.
  final bool fixed;
  final void Function(String month, String currency) onMonth;
  final ValueChanged<PayrollSalariesChoices> onChanged;

  const SalariesPeriodStep({
    super.key,
    required this.months,
    required this.plan,
    required this.snapshot,
    required this.fixed,
    required this.onMonth,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = this.plan;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ResultsPanel(
          icon: Icons.calendar_month_outlined,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.finFeesIconBlueSoft,
          title: l10n.payrollWizardMonthTitle,
          subtitle: l10n.payrollWizardMonthHint,
          child: months.isEmpty
              ? Text(
                  l10n.payrollWizardMonthNone,
                  style: AppTypography.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              : LayoutBuilder(
                  builder: (context, box) {
                    final columns =
                        (box.maxWidth / AppDimensions.payWizardMonthCard)
                            .floor()
                            .clamp(1, 4);
                    final width =
                        (box.maxWidth - AppSpacing.md * (columns - 1)) /
                        columns;
                    return Wrap(
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.md,
                      children: [
                        for (final month in months)
                          SizedBox(
                            width: width,
                            child: _month(context, l10n, month),
                          ),
                      ],
                    );
                  },
                ),
        ),
        if (plan != null) ...[
          if (_currencies(plan).length > 1) _currency(l10n, plan),
          _agents(context, l10n, plan),
        ],
      ],
    );
  }

  List<String> _currencies(PayrollSalariesPlan plan) => [
    for (final month in months)
      if (month.month == plan.choices.month)
        for (final MapEntry(:key, :value) in month.due.entries)
          if (value > 0) key,
  ];

  Widget _month(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPayableMonth month,
  ) {
    final (label, ink) = switch (month.state) {
      PayrollPayableState.toPay => (
        l10n.payrollWizardMonthToPay,
        AppColors.bleuArdoise,
      ),
      PayrollPayableState.partial => (
        l10n.payrollWizardMonthPartial,
        AppColors.gestureWarn,
      ),
      PayrollPayableState.paid => (
        l10n.payrollWizardMonthPaid,
        AppColors.gestureOk,
      ),
    };
    final paid = month.state == PayrollPayableState.paid;
    final amounts = PayrollPaymentLabels.amounts(
      paid ? month.engaged : month.due,
      empty: '0',
    );
    final selected = plan?.choices.month == month.month;
    return WizardChoice(
      icon: Icons.event_note_outlined,
      title: PayrollPaymentLabels.monthTitle(context, month.month),
      hint: month.blocker == null ? null : _blocker(context, l10n, month),
      selected: selected,
      onTap: month.canPay && (!fixed || selected)
          ? () => onMonth(
              month.month,
              month.due.entries.firstWhere((entry) => entry.value > 0).key,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            '$label · $amounts '
            '${paid ? l10n.payrollWizardMonthDone : l10n.payrollWizardMonthDue}',
            style: AppTypography.bodySmall.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (month.state != PayrollPayableState.toPay)
            ClipRRect(
              borderRadius: AppRadius.brPill,
              child: LinearProgressIndicator(
                value: month.progress,
                minHeight: AppDimensions.payStepLine,
                color: ink,
                backgroundColor: AppColors.gestureNeutralSoft,
              ),
            ),
        ],
      ),
    );
  }

  static String _blocker(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPayableMonth month,
  ) => switch (month.blocker) {
    PayrollPaymentRuleFailure(rule: PayrollPaymentRule.attendanceOpen) =>
      l10n.payrollWizardMonthAttendance,
    PayrollPaymentRuleFailure(:final rule) => PayrollPaymentLabels.rule(
      l10n,
      rule,
    ),
    PayrollRuleFailure(:final rule) => PayrollLabels.rule(
      l10n,
      rule,
      month: PayrollPaymentLabels.month(context, month.month),
    ),
    _ => l10n.payrollPaymentsFailed,
  };

  Widget _currency(AppLocalizations l10n, PayrollSalariesPlan plan) =>
      ResultsPanel(
        icon: Icons.currency_exchange_rounded,
        tone: AppColors.bleuArdoise,
        toneSoft: AppColors.finFeesIconBlueSoft,
        title: l10n.payrollWizardCurrency,
        subtitle: l10n.payrollWizardCurrencyHint,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: HrSegments<String>(
            semanticsLabel: l10n.payrollWizardCurrency,
            selected: plan.choices.currency,
            onSelected: (currency) {
              if (!fixed) onMonth(plan.choices.month, currency);
            },
            options: [
              for (final currency in _currencies(plan))
                (value: currency, label: currency, dot: null, count: null),
            ],
          ),
        ),
      );

  Widget _agents(
    BuildContext context,
    AppLocalizations l10n,
    PayrollSalariesPlan plan,
  ) {
    final open = [
      for (final row in plan.rows)
        if (!row.isSettled) row,
    ];
    final selection = plan.choices.selection;
    return ResultsPanel(
      icon: Icons.groups_outlined,
      tone: AppColors.vertSavane,
      toneSoft: AppColors.gestureOkSoft,
      title: l10n.payrollWizardAgentsTitle,
      subtitle: l10n.payrollWizardAgentsHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HrSegments<bool>(
              semanticsLabel: l10n.payrollWizardAgentsTitle,
              selected: selection == null,
              onSelected: (all) => onChanged(
                plan.choices.copyWith(
                  selection: () => all
                      ? null
                      : {
                          for (final row in open)
                            row.staffMemberId.toLowerCase(),
                        },
                ),
              ),
              options: [
                (
                  value: true,
                  label: l10n.payrollWizardAgentsAll,
                  dot: null,
                  count: open.length,
                ),
                (
                  value: false,
                  label: l10n.payrollWizardAgentsSome,
                  dot: null,
                  count: selection?.length,
                ),
              ],
            ),
          ),
          if (selection != null)
            WizardAgentPicker(
              selected: selection,
              onChanged: (next) =>
                  onChanged(plan.choices.copyWith(selection: () => next)),
              agents: [
                for (final row in plan.rows)
                  (
                    id: row.staffMemberId,
                    member: snapshot.member(row.staffMemberId),
                    contract: row.line.contractKind,
                    trailing: row.isSettled
                        ? l10n.payrollPaymentsSettled
                        : PayrollPaymentLabels.money(
                            row.dueInCents,
                            row.line.currency,
                          ),
                    note: row.engagedInCents > 0
                        ? l10n.payrollWizardAlready(
                            PayrollPaymentLabels.money(
                              row.engagedInCents,
                              row.line.currency,
                            ),
                          )
                        : null,
                    enabled: !row.isSettled,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
