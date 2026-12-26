import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_age.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_state.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : le bandeau, les quatre tuiles de l'onglet et les deux onglets.
class ExpenseQueueHero extends StatelessWidget {
  final ExpenseQueueV2State state;
  final ValueChanged<ExpenseQueueTab> onTab;
  final VoidCallback onToPay;
  final void Function(ExpenseVisaList list, {bool recent}) onVisa;

  const ExpenseQueueHero({
    super.key,
    required this.state,
    required this.onTab,
    required this.onToPay,
    required this.onVisa,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tab = state.question.tab;
    final view = state.view;
    final gap = SizedBox(
      height: ExpenseLayout.isNarrow(context) ? AppSpacing.md : AppSpacing.lg,
    );
    final still = MediaQuery.disableAnimationsOf(context);
    return ExpenseHeroFrame(
      overtitle: l10n.depValOvertitle,
      title: l10n.depValTitle,
      subtitle: tab == ExpenseQueueTab.requests
          ? l10n.depValSubtitleRequests
          : l10n.depValSubtitleVisa,
      children: [
        gap,
        // Chargement et erreur : les onglets restent, sans les tuiles (§05).
        if (!state.isFirstLoad &&
            state.status != ExpenseQueueV2Status.failure) ...[
          AnimatedSwitcher(
            duration: still ? Duration.zero : AppMotion.fast,
            child: ExpenseTileGrid(
              key: ValueKey(tab),
              tiles: tab == ExpenseQueueTab.requests
                  ? _requests(l10n)
                  : _visa(l10n),
            ),
          ),
          gap,
        ],
        LayoutBuilder(
          builder: (context, box) {
            final tabs = ExpenseSlidingTabs<ExpenseQueueTab>(
              dark: true,
              selected: tab,
              onSelected: onTab,
              tabs: [
                ExpenseSlidingTab(
                  value: ExpenseQueueTab.requests,
                  label: l10n.depValTabRequests,
                  icon: Icons.send_outlined,
                  count: view.pending.expenses.length,
                ),
                ExpenseSlidingTab(
                  value: ExpenseQueueTab.visa,
                  label: l10n.depValTabVisa,
                  icon: Icons.approval_outlined,
                  count: view.toVisa.expenses.length,
                ),
              ],
            );
            return ExpenseLayout.isNarrow(context)
                ? tabs
                : Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: tabs,
                  );
          },
        ),
      ],
    );
  }

  List<Widget> _requests(AppLocalizations l10n) {
    final view = state.view;
    final pending = view.pending;
    final detail = l10n.depValPendingDetail(pending.expenses.length);
    return [
      ExpenseTileFace(
        icon: Icons.schedule,
        edge: AppColors.depTilePending,
        label: l10n.depRegTilePending,
        figures: ExpenseTileFigure.amounts(pending.byCurrency),
        detail: pending.offExpenseCount == 0
            ? detail
            : '$detail · ${l10n.depValOffExpense(pending.offExpenseCount)}',
      ),
      ExpenseTileFace(
        icon: Icons.warning_amber_rounded,
        edge: AppColors.depTilePending,
        label: l10n.depValLate,
        figures: ExpenseTileFigure.count(view.lateCount),
        detail: view.lateCount == 0
            ? l10n.depValLateNone
            : l10n.depValLateDetail(ExpenseAge.lateDays),
      ),
      ExpenseTileFace(
        icon: Icons.notifications_none_rounded,
        edge: AppColors.depTileToVisa,
        label: l10n.depValReminded,
        figures: ExpenseTileFigure.count(view.remindedCount),
        detail: view.remindedCount == 0
            ? l10n.depValRemindedNone
            : l10n.depValRemindedDetail,
      ),
      ExpenseTileFace(
        icon: Icons.how_to_reg_outlined,
        edge: AppColors.depTileToPay,
        label: l10n.depValToPay,
        figures: ExpenseTileFigure.amounts(view.toPay.byCurrency),
        detail: l10n.depValToPayDetail(view.toPay.count),
        onTap: onToPay,
      ),
    ];
  }

  List<Widget> _visa(AppLocalizations l10n) {
    final view = state.view;
    final list = state.question.visa;
    final oldest = view.oldestVisaDays;
    return [
      ExpenseTileFace(
        icon: Icons.approval_outlined,
        edge: AppColors.depTileToVisa,
        label: l10n.depValTabVisa,
        figures: ExpenseTileFigure.amounts(view.toVisa.byCurrency),
        detail: l10n.depValToVisaDetail(view.toVisa.expenses.length),
        active: list == ExpenseVisaList.toVisa,
        onTap: () => onVisa(ExpenseVisaList.toVisa),
      ),
      ExpenseTileFace(
        icon: Icons.schedule,
        edge: AppColors.depTilePending,
        label: l10n.depValOldest,
        figures: [
          ExpenseTileFigure(
            oldest ?? 0,
            (v) => oldest == null ? l10n.expenseNoValue : l10n.depValDays(v),
          ),
        ],
        detail: oldest == null
            ? l10n.depValOldestNone
            : l10n.depValOldestDetail,
      ),
      ExpenseTileFace(
        icon: Icons.check_circle_outline,
        edge: AppColors.depTileDisbursed,
        label: l10n.depValVisaed30,
        figures: ExpenseTileFigure.count(view.recentVisaedCount),
        detail: l10n.depSheetChainByManager,
        active: list == ExpenseVisaList.visaed,
        onTap: () => onVisa(ExpenseVisaList.visaed, recent: true),
      ),
      ExpenseTileFace(
        icon: Icons.warning_amber_rounded,
        edge: AppColors.depTilePending,
        label: l10n.depRegVisaFlagged,
        figures: ExpenseTileFigure.count(view.flaggedCount),
        detail: view.flaggedCount == 0
            ? l10n.depValFlaggedNone
            : l10n.depValFlaggedDetail,
        active: list == ExpenseVisaList.flagged,
        onTap: () => onVisa(ExpenseVisaList.flagged),
      ),
    ];
  }
}
