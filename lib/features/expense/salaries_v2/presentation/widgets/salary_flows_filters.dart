import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_mode_tabs.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_period_tabs.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_dashed_line.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';

/// Les filtres du journal des sorties (R7) : la période, puis le mode, la
/// nature et l'agent — sur un seul rang dès que la place le permet.
class SalaryFlowsFilters extends StatelessWidget {
  final SalariesState state;
  final TextEditingController search;
  final ValueChanged<ExpenseRegisterPeriod> onPeriod;
  final ValueChanged<PayoutMode?> onMode;
  final ValueChanged<SalaryFlowKind?> onKind;
  final ValueChanged<String> onSearch;

  const SalaryFlowsFilters({
    super.key,
    required this.state,
    required this.search,
    required this.onPeriod,
    required this.onMode,
    required this.onKind,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final question = state.question;
    final flows = state.flows;
    final figures = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return DecoratedBox(
      decoration: ResultsPanel.decoration(),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.depFlowPadH,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExpensePeriodTabs(
              light: true,
              period: question.period,
              range: state.range,
              today: state.view.today,
              yearStart: state.yearStart,
              overridden: false,
              onChanged: onPeriod,
            ),
            const SizedBox(height: AppSpacing.sm),
            LayoutBuilder(
              builder: (context, box) {
                final oneLine =
                    box.maxWidth >=
                    MediaQuery.textScalerOf(
                      context,
                    ).scale(AppBreakpoints.salaryFlowFiltersOneLineMin);
                if (oneLine) {
                  return Row(
                    children: [
                      _modes(),
                      const SizedBox(width: AppSpacing.sm),
                      _kinds(l10n),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: _search(l10n)),
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: [_modes(), _kinds(l10n)],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _search(l10n),
                  ],
                );
              },
            ),
            const ExpenseDashedLine(),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.depSalFlowCount(flows.length),
                    style: const TextStyle(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' · ${SalaryLabels.amounts(SalaryFlow.totalsOf(flows))}',
                  ),
                ],
              ),
              style: figures,
            ),
          ],
        ),
      ),
    );
  }

  Widget _modes() => SalaryModeTabs(
    selected: state.question.mode,
    onSelected: onMode,
    countOf: (mode) =>
        mode == null ? state.flowsAllModes.length : state.countIn(mode),
  );

  Widget _kinds(AppLocalizations l10n) => ExpenseSlidingTabs<SalaryFlowKind?>(
    selected: state.question.kind,
    onSelected: onKind,
    tabs: [
      ExpenseSlidingTab(value: null, label: l10n.depSalKindAll),
      ExpenseSlidingTab(
        value: SalaryFlowKind.salary,
        label: l10n.depSalKindSalaries,
      ),
      ExpenseSlidingTab(
        value: SalaryFlowKind.advance,
        label: l10n.depSalKindAdvances,
      ),
    ],
  );

  Widget _search(AppLocalizations l10n) => EteeloSearchField(
    controller: search,
    hint: l10n.depSalSearch,
    clearLabel: l10n.depSalClearFilters,
    radius: AppRadius.brMd,
    onChanged: onSearch,
  );
}
