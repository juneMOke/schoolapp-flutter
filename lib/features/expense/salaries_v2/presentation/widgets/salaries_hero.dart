import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_hero_frame.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/banner/expense_tile_face.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc A : le bandeau, les quatre tuiles de l'onglet et les trois onglets.
class SalariesHero extends StatelessWidget {
  final SalariesState state;
  final ValueChanged<SalariesTab> onTab;
  final ValueChanged<PayoutMode?> onMode;

  /// L'ordre ouvert le plus récent ; `null` : rien à décaisser.
  final VoidCallback? onOpenLatest;

  /// `null` : le compte n'entre pas dans la Paie.
  final VoidCallback? onLedger;

  const SalariesHero({
    super.key,
    required this.state,
    required this.onTab,
    required this.onMode,
    required this.onOpenLatest,
    required this.onLedger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tab = state.question.tab;
    final gap = SizedBox(
      height: ExpenseLayout.isNarrow(context) ? AppSpacing.md : AppSpacing.lg,
    );
    return ExpenseHeroFrame(
      overtitle: l10n.depSalOvertitle,
      title: l10n.depSalTitle,
      subtitle: switch (tab) {
        SalariesTab.orders => l10n.depSalSubOrders,
        SalariesTab.flows => l10n.depSalSubFlows,
        SalariesTab.advances => l10n.depSalSubAdvances,
      },
      action: onLedger == null
          ? null
          : KubaBannerAction(
              label: l10n.depSalLedger,
              icon: Icons.menu_book_outlined,
              onPressed: onLedger,
              height: AppDimensions.depDialogButton,
              labelStyle: AppTypography.depControl.copyWith(
                fontWeight: FontWeight.w600,
              ),
              iconColor: AppColors.orDoux,
              corners: AppRadius.brMd,
            ),
      children: [
        gap,
        if (state.isReady) ...[
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.fast,
            child: ExpenseTileGrid(
              key: ValueKey(tab),
              tiles: switch (tab) {
                SalariesTab.orders => _orders(context, l10n),
                SalariesTab.flows => _flows(l10n),
                SalariesTab.advances => _advances(l10n),
              },
            ),
          ),
          gap,
        ],
        LayoutBuilder(
          builder: (context, box) {
            final tight = ExpenseLayout.isNarrow(context);
            final tabs = ExpenseSlidingTabs<SalariesTab>(
              dark: true,
              selected: tab,
              onSelected: onTab,
              tabs: [
                ExpenseSlidingTab(
                  value: SalariesTab.orders,
                  label: tight
                      ? l10n.depSalTabOrdersShort
                      : l10n.depSalTabOrders,
                  icon: tight ? null : Icons.receipt_long_outlined,
                  count: state.view.open.length,
                ),
                ExpenseSlidingTab(
                  value: SalariesTab.flows,
                  label: tight ? l10n.depSalTabFlowsShort : l10n.depSalTabFlows,
                  icon: tight ? null : Icons.payments_outlined,
                ),
                ExpenseSlidingTab(
                  value: SalariesTab.advances,
                  label: tight
                      ? l10n.depSalTabAdvancesShort
                      : l10n.depSalTabAdvances,
                  icon: tight ? null : Icons.volunteer_activism_outlined,
                ),
              ],
            );
            return tight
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

  List<Widget> _orders(BuildContext context, AppLocalizations l10n) {
    final view = state.view;
    final oldest = view.oldestOpenMonth;
    final month = view.monthFlows.where((f) => f.kind == SalaryFlowKind.salary);
    return [
      ExpenseTileFace(
        icon: Icons.payments_outlined,
        edge: AppColors.depTileToVisa,
        label: l10n.depSalToPay,
        figures: SalaryLabels.figures(view.remaining),
        detail: [
          l10n.depSalOpenOrders(view.open.length + view.payments.length),
          if (view.priorityCount > 0) l10n.depSalPriority(view.priorityCount),
        ].join(' · '),
        onTap: onOpenLatest,
      ),
      ExpenseTileFace(
        icon: Icons.groups_outlined,
        edge: AppColors.depTilePending,
        label: l10n.depSalUnsettled,
        figures: ExpenseTileFigure.count(view.unsettledAgents),
        detail: oldest == null
            ? l10n.depSalUnsettledNone
            : l10n.depSalUnsettledOldest(PayrollLabels.month(context, oldest)),
      ),
      ExpenseTileFace(
        icon: Icons.check_circle_outline,
        edge: AppColors.depTileDisbursed,
        label: l10n.depSalPaidThisMonth,
        figures: SalaryLabels.figures(SalaryFlow.totalsOf(month)),
        detail: l10n.depSalPayments(month.length),
        onTap: () => onTab(SalariesTab.flows),
      ),
      ExpenseTileFace(
        icon: Icons.schedule,
        edge: AppColors.depTileToPay,
        label: l10n.depSalPreparing,
        figures: SalaryLabels.figures(view.inPreparation),
        detail: l10n.depSalPreparingDetail,
      ),
    ];
  }

  List<Widget> _flows(AppLocalizations l10n) {
    final view = state.view;
    final question = state.question;
    final thisMonth = question.period == ExpenseRegisterPeriod.initial;
    return [
      for (final mode in PayoutMode.values)
        ExpenseTileFace(
          icon: SalaryLabels.modeIcon(mode),
          edge: switch (mode) {
            PayoutMode.cash => AppColors.depTilePending,
            PayoutMode.mobileMoney => AppColors.depTileToPay,
            PayoutMode.bank => AppColors.depTileDisbursed,
          },
          label: PayrollLabels.mode(l10n, mode),
          figures: SalaryLabels.figures(
            SalaryFlow.totalsOf(view.monthFlowsIn(mode)),
          ),
          detail: l10n.depSalOutThisMonth(view.monthFlowsIn(mode).length),
          active: thisMonth && question.mode == mode,
          onTap: () => onMode(mode),
        ),
      ExpenseTileFace(
        icon: Icons.layers_outlined,
        edge: AppColors.depTileToVisa,
        label: l10n.depSalTotalThisMonth,
        figures: SalaryLabels.figures(SalaryFlow.totalsOf(view.monthFlows)),
        detail: l10n.depSalTotalDetail,
        active: thisMonth && question.mode == null,
        onTap: () => onMode(null),
      ),
    ];
  }

  List<Widget> _advances(AppLocalizations l10n) {
    final view = state.view;
    final validated = view.reconciliations.where((r) => r.isValidated);
    return [
      ExpenseTileFace(
        icon: Icons.payments_outlined,
        edge: AppColors.depTilePending,
        label: l10n.depSalCashToday,
        figures: SalaryLabels.figures(SalaryFlow.totalsOf(view.cashToday())),
        detail: l10n.depSalCashTodayDetail,
      ),
      ExpenseTileFace(
        icon: Icons.volunteer_activism_outlined,
        edge: AppColors.depTileToVisa,
        label: l10n.depSalAdvancesOngoing,
        figures: SalaryLabels.figures(view.advancesToWithhold),
        detail: l10n.depSalAdvancesDetail(view.ongoingAdvances.length),
      ),
      ExpenseTileFace(
        icon: Icons.check_circle_outline,
        edge: AppColors.depTileDisbursed,
        label: l10n.depSalReconciled,
        figures: [
          ExpenseTileFigure(
            validated.where((r) => r.isReconciled).length,
            (v) => l10n.depSalReconciledValue(v, validated.length),
          ),
        ],
        detail: l10n.depSalReconciledDetail,
      ),
      ExpenseTileFace(
        icon: Icons.schedule,
        edge: AppColors.depTilePending,
        label: l10n.depSalRemaining,
        figures: SalaryLabels.figures(view.remaining),
        detail: l10n.depSalRemainingDetail,
        onTap: () => onTab(SalariesTab.orders),
      ),
    ];
  }
}
