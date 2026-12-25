import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B : « Tout » et le tri des demandes, ou le choix du visa ; la somme
/// de la liste, par devise.
class ExpenseQueueToolbar extends StatelessWidget {
  final ExpenseQueueV2State state;

  /// `null` : le compte ne décide pas, rien ne se coche.
  final VoidCallback? onToggleAll;
  final ValueChanged<ExpenseQueueV2Sort> onSort;
  final void Function(ExpenseVisaList list, {bool recent}) onVisa;

  const ExpenseQueueToolbar({
    super.key,
    required this.state,
    required this.onToggleAll,
    required this.onSort,
    required this.onVisa,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final view = state.view;
    final question = state.question;
    final onToggleAll = this.onToggleAll;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.sm,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.sm,
          children: question.tab == ExpenseQueueTab.requests
              ? [
                  if (onToggleAll != null) _all(l10n, onToggleAll),
                  ExpenseSlidingTabs<ExpenseQueueV2Sort>(
                    selected: question.sort,
                    onSelected: onSort,
                    tabs: [
                      ExpenseSlidingTab(
                        value: ExpenseQueueV2Sort.oldest,
                        label: l10n.depValSortOldest,
                      ),
                      ExpenseSlidingTab(
                        value: ExpenseQueueV2Sort.amount,
                        label: l10n.expenseQueueSortAmount,
                      ),
                      ExpenseSlidingTab(
                        value: ExpenseQueueV2Sort.requester,
                        label: l10n.expenseQueueSortRequester,
                      ),
                    ],
                  ),
                ]
              : [
                  ExpenseSlidingTabs<ExpenseVisaList>(
                    selected: question.visa,
                    onSelected: onVisa,
                    tabs: [
                      ExpenseSlidingTab(
                        value: ExpenseVisaList.toVisa,
                        label: l10n.depValTabVisa,
                        dot: AppColors.feeStatusPartial,
                        count: view.toVisa.expenses.length,
                      ),
                      ExpenseSlidingTab(
                        value: ExpenseVisaList.visaed,
                        label: l10n.expenseVisaVisaed,
                        dot: AppColors.feeStatusPaid,
                        count: view.visaedCount,
                      ),
                      ExpenseSlidingTab(
                        value: ExpenseVisaList.flagged,
                        label: l10n.expenseVisaFlagged,
                        dot: AppColors.feeStatusDue,
                        count: view.flaggedCount,
                      ),
                    ],
                  ),
                  if (question.visa == ExpenseVisaList.visaed &&
                      question.recent)
                    ResultsFilterChip(
                      label: l10n.depValLast30,
                      clearLabel: l10n.depRegRemoveFilter(l10n.depValLast30),
                      onClear: () => onVisa(ExpenseVisaList.visaed),
                    ),
                ],
        ),
        Text(
          ExpenseRegisterLabels.tallies(view.totals),
          style: AppTypography.finance.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _all(AppLocalizations l10n, VoidCallback onToggleAll) => InkWell(
    onTap: onToggleAll,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: AppDimensions.minTouchTarget,
          child: Checkbox(
            tristate: true,
            value: state.allSelected
                ? true
                : state.selection.isEmpty
                ? false
                : null,
            semanticLabel: l10n.expenseQueueSelectAll,
            onChanged: (_) => onToggleAll(),
          ),
        ),
        ExcludeSemantics(
          child: Text(
            l10n.depValAll,
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    ),
  );
}
