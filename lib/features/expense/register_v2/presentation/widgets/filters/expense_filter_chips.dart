import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_filter_chip.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les filtres posés, chacun avec sa croix, puis « Tout effacer » (R4). Le
/// renvoi du tableau de bord y est le premier (R1).
class ExpenseFilterChips extends StatelessWidget {
  final ExpenseRegisterV2State state;
  final ValueChanged<ExpenseRegisterFilter> onFilter;
  final VoidCallback onClearOrigin;
  final VoidCallback onClearAll;

  const ExpenseFilterChips({
    super.key,
    required this.state,
    required this.onFilter,
    required this.onClearOrigin,
    required this.onClearAll,
  });

  /// La recherche se voit et s'efface dans son champ : pas de pastille.
  static bool visible(ExpenseRegisterV2State state) =>
      state.origin != null || state.filter.isActive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filter = state.filter;
    final types = state.snapshot.typesById;
    Widget chip(String label, VoidCallback onClear) => ResultsFilterChip(
      label: label,
      clearLabel: l10n.depRegRemoveFilter(label),
      onClear: onClear,
    );
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (state.origin?.label case final label?) chip(label, onClearOrigin),
        for (final id in filter.typeIds)
          chip(
            types[id]?.shortLabel ?? l10n.expenseTypeUnknown,
            () => onFilter(filter.toggleType(id)),
          ),
        if (filter.status case final status?)
          chip(
            expenseStatusLabel(l10n, status),
            () => onFilter(filter.withStatus(null)),
          ),
        if (filter.visa case final visa?)
          chip(
            ExpenseRegisterLabels.visa(l10n, visa),
            () => onFilter(filter.withVisa(null)),
          ),
        if (filter.source case final source?)
          chip(
            expenseFundingLabel(l10n, source),
            () => onFilter(filter.withoutSource()),
          ),
        if (filter.currency case final currency?)
          chip(
            ExpenseOverviewLabels.title(l10n, currency),
            () => onFilter(filter.withoutCurrency()),
          ),
        TextButton.icon(
          onPressed: onClearAll,
          style: TextButton.styleFrom(foregroundColor: AppColors.bleuArdoise),
          icon: const Icon(Icons.restart_alt_rounded),
          label: Text(l10n.depRegClearAll),
        ),
      ],
    );
  }
}
