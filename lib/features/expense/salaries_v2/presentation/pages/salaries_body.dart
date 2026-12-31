import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/states/expense_results_error_state.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/pages/salaries_actions.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salaries_hero.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_advances_tab.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_flows_tab.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_orders_tab.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dépenses salariales : bandeau (A), puis l'onglet choisi.
class SalariesBody extends StatelessWidget {
  final SalariesState state;
  final SalariesCubit cubit;
  final SalariesActions actions;
  final TextEditingController search;
  final bool online;

  const SalariesBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.actions,
    required this.search,
    required this.online,
  });

  void _clear() {
    search.clear();
    cubit.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final open = state.view.open;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SalariesHero(
          state: state,
          onTab: cubit.setTab,
          onMode: cubit.toggleMonthMode,
          onOpenLatest: open.isEmpty
              ? null
              : () => actions.openOrder(open.first),
          onLedger: actions.openPayments,
        ),
        const SizedBox(height: AppSpacing.lg),
        ..._content(context),
      ],
    );
  }

  List<Widget> _content(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final failure = state.failure;
    if (state.status == SalariesStatus.failure && failure != null) {
      return [ExpenseResultsErrorState(failure: failure, onRetry: cubit.load)];
    }
    if (!state.isReady) {
      return [
        DecoratedBox(
          decoration: ResultsPanel.decoration(),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: EteeloListSkeleton(
              rowCount: 6,
              semanticsLabel: l10n.depSalLoading,
            ),
          ),
        ),
      ];
    }
    final refused = state.toRegularize.length;
    return [
      if (!online) ...[
        DashboardOfflineNote(message: l10n.depSalOffline),
        const SizedBox(height: AppSpacing.md),
      ],
      if (refused > 0) ...[
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: actions.openPayments,
            borderRadius: AppRadius.brMd,
            child: PayrollTone.alert.notice(
              l10n.depSalRegularize(refused),
              icon: Icons.warning_amber_rounded,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      EtRiseIn(
        key: ValueKey(state.question.tab),
        offset: const Offset(0, AppDimensions.finBillRise),
        duration: AppMotion.emphasis,
        child: _tab(l10n),
      ),
    ];
  }

  Widget _tab(AppLocalizations l10n) => switch (state.question.tab) {
    SalariesTab.orders
        when state.view.cards.isEmpty && state.view.payments.isEmpty =>
      EteeloEmptyResult(
        medallionIcon: Icons.receipt_long_outlined,
        label: l10n.depSalEmptyOrders,
        description: l10n.depSalEmptyOrdersHint,
        primaryAction: EteeloButton.secondary(
          label: l10n.depSalOpenPayroll,
          onPressed: actions.openPayments,
          fullWidth: false,
        ),
      ),
    SalariesTab.orders => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PaymentsGatewayPanel(gate: PaymentsGate.pay),
        SalaryOrdersTab(
          view: state.view,
          canPay: actions.canPay,
          onOpen: actions.openOrder,
        ),
      ],
    ),
    SalariesTab.flows => SalaryFlowsTab(
      state: state,
      search: search,
      onPeriod: cubit.setPeriod,
      onMode: cubit.setMode,
      onKind: cubit.setKind,
      onSearch: cubit.setSearch,
      onClear: _clear,
      onOpen: actions.openFlow,
    ),
    SalariesTab.advances => SalaryAdvancesTab(
      state: state,
      onOpenOrder: actions.openOrder,
      onOpenAgent: actions.openAgent,
    ),
  };
}
