import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/states/expense_results_error_state.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_batch_bar.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_day_list.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_hero.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_scope.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_states.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_queue_toolbar.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/widgets/expense_visa_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Validations : bandeau (A), tri ou visa (B), lot (C), jours (D).
class ExpenseQueueV2Body extends StatelessWidget {
  final ExpenseQueueV2State state;
  final ExpenseQueueV2Cubit cubit;
  final ExpenseQueueScope scope;
  final Key listKey;
  final ExpenseVoucherReader? loadVoucher;
  final VoidCallback onToPay;
  final void Function(ExpenseGesture gesture, String note) onBatch;
  final ValueChanged<int> onPage;

  const ExpenseQueueV2Body({
    super.key,
    required this.state,
    required this.cubit,
    required this.scope,
    required this.listKey,
    required this.loadVoucher,
    required this.onToPay,
    required this.onBatch,
    required this.onPage,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ExpenseQueueHero(
        state: state,
        onTab: cubit.setTab,
        onToPay: onToPay,
        onVisa: cubit.setVisa,
      ),
      const SizedBox(height: AppDimensions.depBlockGap),
      ..._content(context),
    ],
  );

  List<Widget> _content(BuildContext context) {
    if (state.isFirstLoad) return const [ExpenseQueueLoading()];
    final failure = state.failure;
    if (state.status == ExpenseQueueV2Status.failure && failure != null) {
      return [ExpenseResultsErrorState(failure: failure, onRetry: cubit.load)];
    }
    final requests = state.question.tab == ExpenseQueueTab.requests;
    final selected = requests ? state.selected : const <Expense>[];
    const gap = SizedBox(height: AppSpacing.md);
    final toolbar = ExpenseQueueToolbar(
      state: state,
      onToggleAll: scope.canDecide ? cubit.toggleEvery : null,
      onSort: cubit.setSort,
      onVisa: cubit.setVisa,
    );
    return [
      if (!scope.online) ...[
        DashboardOfflineNote(
          message: AppLocalizations.of(context)!.depValOffline,
        ),
        gap,
      ],
      if (!scope.canDecide) ...[_note(context, requests), gap],
      // Hors des totaux et du lot : un paiement se décide seul.
      PaymentsGatewayPanel(
        gate: requests ? PaymentsGate.approve : PaymentsGate.review,
      ),
      if (!requests) ...[toolbar, gap],
      KeyedSubtree(
        key: listKey,
        child: state.view.days.isEmpty
            ? ExpenseQueueEmpty(state: state)
            : EtRiseIn(
                key: ValueKey((state.question.tab, state.question.visa)),
                offset: const Offset(0, AppDimensions.finBillRise),
                duration: AppMotion.emphasis,
                child: ExpenseQueueDayList(
                  state: state,
                  scope: scope,
                  loadVoucher: loadVoucher,
                  header: requests ? _header(toolbar, selected) : null,
                  onToggleDay: cubit.toggleDay,
                  onToggleAll: cubit.toggleAllDays,
                  onSelectDay: cubit.toggleSelectedDay,
                  onPage: onPage,
                ),
              ),
      ),
    ];
  }

  /// Le tri et la barre de lot coiffent les jours, dans le même cadre.
  Widget _header(Widget toolbar, List<Expense> selected) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.tight,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar,
        if (selected.isNotEmpty && scope.canDecide)
          ExpenseQueueBatchBar(
            selected: selected,
            totals: ExpenseQueueV2Day.tally(
              selected,
              (e) => scope.types[e.typeId]?.code,
            ),
            online: scope.online,
            onClear: cubit.clearSelection,
            onDecide: onBatch,
          ),
      ],
    ),
  );

  Widget _note(BuildContext context, bool requests) {
    final l10n = AppLocalizations.of(context)!;
    final mine = scope.canWrite
        ? state.view.pending.expenses.where(scope.isMine).length
        : 0;
    return ExpenseQueueReadOnlyNote(
      text: !requests
          ? l10n.depValVisaReadOnly
          : mine == 0
          ? l10n.depValReadOnly
          : l10n.depValReadOnlyMine(mine),
    );
  }
}
