import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/dashboard_situation_note.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_dashboard_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_state.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_navigation.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_period_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_card.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_period_bar.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_dashboard_figures.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/states/expense_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Dépenses ▸ Tableau de bord — ce que l'école a décaissé, ce qu'elle a
/// engagé et ce qu'elle doit encore payer, **calculé par le serveur** (v4) sur
/// la période partagée avec le registre. En ligne : rien de local n'y est
/// ajouté, et l'heure du calcul est affichée.
class ExpenseDashboardPage extends StatelessWidget {
  const ExpenseDashboardPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider<ExpenseDashboardCubit>(
    create: (_) => getIt<ExpenseDashboardCubit>()..load(),
    child: const ExpenseDashboardView(),
  );
}

class ExpenseDashboardView extends StatelessWidget {
  const ExpenseDashboardView({super.key});

  @override
  Widget build(BuildContext context) => AppPageBackground(
    width: PageContentWidth.wide,
    child: BlocBuilder<ExpenseDashboardCubit, ExpenseDashboardState>(
      builder: _body,
    ),
  );

  Widget _body(BuildContext context, ExpenseDashboardState state) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ExpenseDashboardCubit>();
    final range = state.shownRange;
    final label = ExpensePeriodLabel.of(context, state.period, range);
    final dashboard = state.dashboard;
    final failure = state.failure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseCard(
          child: ExpensePeriodBar(
            period: state.period,
            range: range,
            canGoBack: state.canGoBack,
            onGranularityChanged: cubit.setGranularity,
            onPrevious: cubit.previousPeriod,
            onNext: cubit.nextPeriod,
            onCurrent: cubit.currentPeriod,
          ),
        ),
        if (state.status == ExpenseLoadStatus.ready && dashboard != null)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: DashboardSituationNote(
              at: dashboard.context.generatedAt,
              onRefresh: cubit.retry,
            ),
          )
        else
          const SizedBox(height: AppDimensions.spacingM),
        if (state.status == ExpenseLoadStatus.failure && failure != null)
          ExpenseResultsErrorState(failure: failure, onRetry: cubit.retry)
        else if (state.isLoading || dashboard == null) ...[
          const EteeloKpiBandSkeleton(count: 4),
          const SizedBox(height: AppDimensions.spacingM),
          const EteeloChartSkeleton(),
        ] else
          ExpenseDashboardFigures(
            dashboard: dashboard,
            types: state.types,
            period: state.period,
            label: label,
            empty: _empty(context, l10n, state, label),
            onOpenType: (typeId) {
              cubit.requestRegisterType(typeId);
              _openRegister(context, l10n);
            },
            onOpenRegister: () => _openRegister(context, l10n),
          ),
      ],
    );
  }

  static void _openRegister(BuildContext context, AppLocalizations l10n) =>
      openExpenseRegister(context, title: l10n.subMenuExpenseRegister);

  /// Sous le mois, le vide s'élargit d'abord ; à partir du mois, il n'y a
  /// plus rien à élargir — on va au registre.
  Widget _empty(
    BuildContext context,
    AppLocalizations l10n,
    ExpenseDashboardState state,
    ExpensePeriodLabel label,
  ) {
    final cubit = context.read<ExpenseDashboardCubit>();
    final widen = state.period.canWidenToMonth;
    final register = EteeloButton.secondary(
      label: l10n.expenseOpenRegister,
      icon: Icons.receipt_long_outlined,
      onPressed: () => _openRegister(context, l10n),
      fullWidth: false,
    );
    return EteeloEmptyResult(
      label: l10n.expenseEmptyPeriodTitle(label.demonstrative),
      description: l10n.expenseDashboardEmptyMessage(label.detail),
      medallionIcon: Icons.date_range_outlined,
      fullWidthCard: true,
      primaryAction: widen
          ? EteeloButton.primary(
              label: l10n.expenseShowWholeMonth,
              icon: Icons.calendar_month_outlined,
              onPressed: cubit.showWholeMonth,
              fullWidth: false,
            )
          : EteeloButton.primary(
              label: l10n.expenseOpenRegister,
              icon: Icons.receipt_long_outlined,
              onPressed: () => _openRegister(context, l10n),
              fullWidth: false,
            ),
      secondaryAction: widen ? register : null,
    );
  }
}
