import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/todo/expense_todo_panel.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/todo/expense_todo_points.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/banner/expense_overview_hero.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/shares/expense_families_panel.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/shares/expense_marks_panel.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/shares/expense_sources_panel.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/bloc/expense_overview_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/states/expense_results_error_state.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_todo.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_two_up.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_evolution_panel.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_scroll_reveal.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/states/expense_overview_states.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où mène chaque geste de la page.
class ExpenseOverviewLinks {
  final VoidCallback onToPay;
  final VoidCallback onRequests;
  final VoidCallback onVisa;

  /// `null` : le compte n'entre pas dans les Dépenses salariales.
  final VoidCallback? onSalaries;
  final void Function(Set<String> ids, String label, {String? currency})
  onExpenses;
  final void Function(
    String label, {
    required String currency,
    ExpenseDateRange? range,
    Set<String> typeIds,
  })
  onPaid;

  /// Une source, toutes devises : la carte les montre ensemble.
  final void Function(String label, ExpenseFundingSource source) onSource;

  /// `null` : le compte ne dépose pas de demande.
  final VoidCallback? onNew;

  const ExpenseOverviewLinks({
    required this.onToPay,
    required this.onRequests,
    required this.onVisa,
    required this.onSalaries,
    required this.onExpenses,
    required this.onPaid,
    required this.onSource,
    required this.onNew,
  });
}

/// Le bandeau (A), puis les blocs B, C et D, ou un état.
class ExpenseOverviewBody extends StatelessWidget {
  final ExpenseOverviewState state;
  final ExpenseOverviewCubit cubit;
  final ExpenseOverviewLinks links;

  const ExpenseOverviewBody({
    super.key,
    required this.state,
    required this.cubit,
    required this.links,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseOverviewHero(
          state: state,
          onPeriod: cubit.setPeriod,
          onToPay: links.onToPay,
          onPending: links.onRequests,
          onVisa: links.onVisa,
        ),
        const SizedBox(height: AppSpacing.lg),
        ..._content(context, box.maxWidth),
      ],
    ),
  );

  List<Widget> _content(BuildContext context, double width) {
    final l10n = AppLocalizations.of(context)!;
    final overview = state.overview;
    final failure = state.failure;
    if (overview == null) {
      return [
        if (failure != null)
          ExpenseResultsErrorState(failure: failure, onRetry: cubit.load)
        else
          ExpenseOverviewLoading(width: width),
      ];
    }
    if (overview.isEmpty && !state.busy && state.isYear) {
      return [ExpenseOverviewEmpty(onNew: links.onNew)];
    }
    final date = formatSchoolDateTime(overview.context.generatedAt);
    final panels = _panels(context, overview, width);
    final still = MediaQuery.disableAnimationsOf(context);
    return [
      if (failure != null || overview.fromCache) ...[
        DashboardOfflineNote(
          message: overview.fromCache
              ? l10n.depTdbOffline(date)
              : l10n.depTdbKept(date),
        ),
        const SizedBox(height: AppSpacing.md),
      ],
      // Les chiffres d'avant restent, estompés, le temps de la réponse.
      AnimatedOpacity(
        opacity: state.busy ? 0.55 : 1,
        duration: still ? Duration.zero : AppMotion.standard,
        child: Column(
          key: ValueKey(overview.context.periodStart),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, panel) in panels.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sectionGap),
              EteeloScrollReveal(index: i, child: panel),
            ],
          ],
        ),
      ),
    ];
  }

  /// Les salaires comptent dans le chiffre, mais ne sont pas au Registre : la
  /// pastille le dit.
  static String _label(AppLocalizations l10n, String label, bool salaries) =>
      salaries ? l10n.depTdbExceptSalaries(label) : label;

  List<Widget> _panels(
    BuildContext context,
    ExpenseOverview overview,
    double width,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final misc = overview.todo
        .where((t) => t.code == ExpenseTodoCode.miscOver15)
        .firstOrNull
        ?.byCurrency;
    return [
      ExpenseTodoPanel(
        overview: overview,
        width: width,
        actions: ExpenseTodoActions(
          onRequests: links.onRequests,
          onVisa: links.onVisa,
          onSalaries: links.onSalaries,
          onExpenses: links.onExpenses,
        ),
      ),
      ExpenseEvolutionPanel(
        overview: overview,
        width: width,
        isYear: state.isYear,
        cumulative: state.cumulative,
        onCumulative: cubit.setCumulative,
        onBucket: (days, block, salaries) => links.onPaid(
          _label(l10n, ExpenseOverviewLabels.days(context, days), salaries),
          range: days,
          currency: block.currency,
        ),
      ),
      FinDashTwoUp(
        width: width,
        children: [
          for (final block in overview.currencies)
            ExpenseFamiliesPanel(
              block: block,
              salariesVisible: overview.salariesVisible,
              miscHigh: (misc?[block.currency]?.count ?? 0) > 0,
              types: state.local.typesById,
              onSalaries: links.onSalaries,
              onType: (type, label) => links.onPaid(
                label,
                typeIds: {type.typeId},
                currency: block.currency,
              ),
            ),
        ],
      ),
      FinDashTwoUp(
        width: width,
        children: [
          ExpenseSourcesPanel(
            overview: overview,
            onSource: (source, label) => links.onSource(
              _label(l10n, label, overview.salariesVisible),
              source,
            ),
          ),
          ExpenseMarksPanel(marks: overview.benchmarks),
        ],
      ),
    ];
  }
}
