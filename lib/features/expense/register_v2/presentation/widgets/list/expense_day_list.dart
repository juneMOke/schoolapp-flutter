import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_view.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_day_header_v2.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_v2.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_days_panel.dart';

/// Bloc D : les jours repliables, dix par page.
class ExpenseDayList extends StatelessWidget {
  final ExpenseRegisterV2State state;
  final ExpenseRowScope scope;
  final ValueChanged<ExpenseRegisterDay> onToggleDay;
  final VoidCallback onToggleAll;
  final ValueChanged<int> onPage;

  const ExpenseDayList({
    super.key,
    required this.state,
    required this.scope,
    required this.onToggleDay,
    required this.onToggleAll,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) => ExpenseDaysPanel(
    total: state.view.days.length,
    hint: AppLocalizations.of(context)!.depRegDaysHint,
    everyDayOpen: state.everyDayOpen,
    onToggleAll: onToggleAll,
    page: state.page,
    pageCount: state.view.pageCount,
    daysPerPage: ExpenseRegisterV2View.daysPerPage,
    onPage: onPage,
    days: [for (final day in state.days) day.day],
    dayBuilder: (i, wide) => _day(state.days[i], wide),
  );

  Widget _day(ExpenseRegisterDay day, bool wide) {
    final open = state.isOpen(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseDayHeaderV2(
          day: day,
          types: scope.types,
          open: open,
          onToggle: () => onToggleDay(day),
        ),
        EteeloDisclosure(
          open: open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wide) const _ColumnHeads(),
              for (final (i, expense) in day.expenses.indexed)
                EtRiseIn(
                  key: ValueKey(expense.id),
                  delay:
                      AppMotion.rowStagger *
                      (i < AppMotion.rowCascadeCap
                          ? i
                          : AppMotion.rowCascadeCap),
                  duration: AppMotion.slideIn,
                  offset: const Offset(0, AppDimensions.depRowDrop),
                  child: ExpenseRowV2(
                    expense: expense,
                    scope: scope,
                    wide: wide,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// L'en-tête des colonnes, terre cuite ; aligné sur [ExpenseRowV2].
class _ColumnHeads extends StatelessWidget {
  const _ColumnHeads();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget head(String text, int flex, {bool end = false}) => Expanded(
      flex: flex,
      child: Text(
        text.toUpperCase(),
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: AppTypography.labelCaps.copyWith(
          color: AppColors.financeTableHeaderInk,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    return Container(
      color: AppColors.financeTableHeader,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            flex: AppDimensions.depColExpense,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start:
                    AppDimensions.depRowMedallion +
                    AppSpacing.md +
                    AppDimensions.depRowEdge,
              ),
              child: Row(children: [head(l10n.depRegColExpense, 1)]),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          head(l10n.depRegColType, AppDimensions.depColType),
          head(l10n.depRegColAmount, AppDimensions.depColAmount, end: true),
          const SizedBox(width: AppSpacing.md),
          head(l10n.depRegColCircuit, AppDimensions.depColCircuit),
          head(l10n.depRegColActions, AppDimensions.depColActions, end: true),
        ],
      ),
    );
  }
}
