import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/debounced_search_field.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/arrears/arrears_table.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_member_search.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 1 : qui l'on paie, et combien. [plan] `null` : l'école ne doit rien.
class ArrearsAgentsStep extends StatefulWidget {
  final PayrollArrearsPlan? plan;
  final List<String> currencies;
  final PayrollSnapshot snapshot;

  /// `null` : un brouillon repris garde sa devise.
  final ValueChanged<String>? onCurrency;
  final ValueChanged<PayrollArrearsChoices> onChanged;

  const ArrearsAgentsStep({
    super.key,
    required this.plan,
    required this.currencies,
    required this.snapshot,
    required this.onCurrency,
    required this.onChanged,
  });

  @override
  State<ArrearsAgentsStep> createState() => _ArrearsAgentsStepState();
}

class _ArrearsAgentsStepState extends State<ArrearsAgentsStep> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final plan = widget.plan;
    if (plan == null || plan.rows.isEmpty) {
      return EteeloEmptyResult(
        medallionIcon: Icons.task_alt_rounded,
        label: l10n.payrollWizardArrearsNone,
        description: l10n.payrollWizardArrearsNoneHint,
      );
    }
    final shown = [
      for (final row in plan.rows)
        if (switch (widget.snapshot.member(row.staffMemberId)) {
          final member? => StaffMemberSearch.matches(member, _search),
          null => true,
        })
          row,
    ];
    final onCurrency = widget.onCurrency;
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                plan.order == PayrollArrearsOrder.priorityFirst
                    ? l10n.payrollWizardPriorityFirst
                    : l10n.payrollWizardOldestFirst,
                style: AppTypography.labelLarge.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              if (widget.currencies.length > 1 && onCurrency != null)
                HrSegments<String>(
                  semanticsLabel: l10n.payrollWizardCurrency,
                  selected: plan.choices.currency,
                  onSelected: onCurrency,
                  options: [
                    for (final currency in widget.currencies)
                      (
                        value: currency,
                        label: currency,
                        dot: null,
                        count: null,
                      ),
                  ],
                ),
              SizedBox(
                width: box.maxWidth < AppBreakpoints.dataTableCardsMax
                    ? box.maxWidth
                    : AppDimensions.payWizardSearch,
                child: DebouncedSearchField(
                  query: _search,
                  label: l10n.payrollPaymentsSearchAgent,
                  hint: l10n.payrollPaymentsSearchAgent,
                  hideLabel: true,
                  onChanged: (text) => setState(() => _search = text),
                ),
              ),
            ],
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: AppDimensions.payWizardSearch,
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                tristate: true,
                value: plan.selectedCount == 0
                    ? false
                    : plan.selectedCount == plan.rows.length
                    ? true
                    : null,
                title: Text(l10n.payrollWizardCheckAll),
                onChanged: (_) => widget.onChanged(
                  plan.choices.copyWith(
                    selection: () =>
                        plan.selectedCount == plan.rows.length ? {} : null,
                  ),
                ),
              ),
            ),
          ),
          DashPager(
            total: shown.length,
            question: (plan.choices.currency, _search),
            builder: (from, to) => ArrearsTable(
              rows: shown.sublist(from, to),
              plan: plan,
              snapshot: widget.snapshot,
              onChanged: widget.onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
