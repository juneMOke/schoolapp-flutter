import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/states/expense_results_error_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_day.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/filters/expense_filter_bar.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/filters/expense_filter_chips.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_day_list.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_scope.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/states/expense_register_states.dart';

import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le Registre : bandeau (A), filtres (C), liste ou état (D).
class ExpenseRegisterV2Body extends StatelessWidget {
  final ExpenseRegisterV2State state;
  final Key listKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ExpenseRowScope scope;
  final VoidCallback onCreate;
  final ValueChanged<ExpenseRegisterPeriod> onPeriod;
  final ValueChanged<ExpenseTile> onTile;
  final ValueChanged<ExpenseRegisterFilter> onFilter;
  final VoidCallback onClearOrigin;
  final VoidCallback onClearAll;
  final ValueChanged<ExpenseRegisterDay> onToggleDay;
  final VoidCallback onToggleAll;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;

  /// Les échéances à préparer ; rien quand il n'y en a pas.
  final Widget? reminders;

  const ExpenseRegisterV2Body({
    super.key,
    required this.state,
    required this.listKey,
    required this.controller,
    required this.focusNode,
    required this.scope,
    required this.onCreate,
    required this.onPeriod,
    required this.onTile,
    required this.onFilter,
    required this.onClearOrigin,
    required this.onClearAll,
    required this.onToggleDay,
    required this.onToggleAll,
    required this.onPage,
    required this.onRetry,
    this.reminders,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PermissionGate.access(
        kExpenseWriteAccess,
        fallback: _hero(null),
        child: _hero(onCreate),
      ),
      const SizedBox(height: AppDimensions.depBlockGap),
      ..._content(context),
    ],
  );

  Widget _hero(VoidCallback? create) => ExpenseHero(
    state: state,
    onCreate: create,
    onPeriod: onPeriod,
    onTile: onTile,
  );

  List<Widget> _content(BuildContext context) {
    if (state.isFirstLoad) return const [ExpenseRegisterLoading()];
    final failure = state.failure;
    if (state.status == ExpenseRegisterStatus.failure && failure != null) {
      return [ExpenseResultsErrorState(failure: failure, onRetry: onRetry)];
    }
    return [
      if (!scope.online) ...[
        DashboardOfflineNote(
          message: AppLocalizations.of(context)!.depRegOffline,
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      ?reminders,
      ExpenseFilterBar(
        state: state,
        controller: controller,
        focusNode: focusNode,
        onFilter: onFilter,
      ),
      if (ExpenseFilterChips.visible(state)) ...[
        const SizedBox(height: AppSpacing.sm),
        ExpenseFilterChips(
          state: state,
          onFilter: onFilter,
          onClearOrigin: onClearOrigin,
          onClearAll: onClearAll,
        ),
      ],
      const SizedBox(height: AppDimensions.depBlockGap),
      KeyedSubtree(
        key: listKey,
        child: state.view.count == 0
            ? ExpenseRegisterEmpty(
                filtered: state.view.periodCount > 0,
                period: ExpenseRegisterLabels.scope(
                  AppLocalizations.of(context)!,
                  state.period.scope,
                ).toLowerCase(),
                window: ExpenseRegisterLabels.window(
                  context,
                  state.period,
                  state.view.range,
                ),
                onReset: onClearAll,
                onYear:
                    state.period.scope == ExpenseRegisterScope.year ||
                        state.period.scope == ExpenseRegisterScope.all
                    ? null
                    : () => onPeriod(
                        const ExpenseRegisterPeriod(ExpenseRegisterScope.year),
                      ),
              )
            // La liste remonte quand la question change, pas à la frappe (M2).
            : EtRiseIn(
                key: ValueKey((
                  state.period,
                  state.filter.withText(''),
                  state.page,
                )),
                offset: const Offset(0, AppDimensions.finBillRise),
                duration: AppMotion.modeSwitch,
                child: ExpenseDayList(
                  state: state,
                  scope: scope,
                  onToggleDay: onToggleDay,
                  onToggleAll: onToggleAll,
                  onPage: onPage,
                ),
              ),
      ),
    ];
  }
}
