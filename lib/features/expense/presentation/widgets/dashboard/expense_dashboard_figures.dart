import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_period_labels.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/common/expense_section_note.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_breakdown_card.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_dashboard_kpi_band.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_evolution_card.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_insights_row.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les chiffres du serveur, une fois reçus : le bandeau d'abord (il reste à
/// zéro sur une fenêtre vide — le reste à payer est un stock), puis, par
/// devise qui a bougé, l'évolution et la répartition, puis les encarts.
class ExpenseDashboardFigures extends StatelessWidget {
  final ExpenseStatsDashboard dashboard;
  final Map<String, ExpenseType> types;
  final ExpensePeriod period;
  final ExpensePeriodLabel label;

  /// Ce qui remplace graphiques et répartition quand rien n'a bougé.
  final Widget empty;
  final ValueChanged<String> onOpenType;
  final VoidCallback onOpenRegister;

  const ExpenseDashboardFigures({
    super.key,
    required this.dashboard,
    required this.types,
    required this.period,
    required this.label,
    required this.empty,
    required this.onOpenType,
    required this.onOpenRegister,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Une devise sans aucun mouvement n'a ni courbe ni anneau à montrer :
    // elle reste dans le bandeau, à zéro.
    final moving = [
      for (final block in dashboard.currencies)
        if (!block.isQuiet) block,
    ];
    final withTotal = [
      for (final block in moving)
        if (!block.total.isZero) block,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpenseDashboardKpiBand(dashboard: dashboard),
        ExpenseSectionNote(text: l10n.expensePaidOnNote),
        const SizedBox(height: AppDimensions.spacingM),
        if (dashboard.isEmpty)
          empty
        else ...[
          if (moving.isNotEmpty)
            _CurrencyPair(
              children: [
                for (final block in moving)
                  ExpenseEvolutionCard(
                    block: block,
                    granularity: dashboard.granularity,
                    period: period.granularity,
                    periodDetail: label.detail,
                  ),
              ],
            ),
          if (withTotal.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spacingM),
            _CurrencyPair(
              children: [
                for (final block in withTotal)
                  ExpenseBreakdownCard(
                    block: block,
                    types: types,
                    onOpenType: onOpenType,
                  ),
              ],
            ),
          ],
        ],
        const SizedBox(height: AppDimensions.spacingM),
        ExpenseInsightsRow(
          dashboard: dashboard,
          types: types,
          demonstrative: label.demonstrative,
          onOpenRegister: onOpenRegister,
        ),
      ],
    );
  }
}

/// Une carte par devise, **côte à côte** dès que la largeur le permet, l'une
/// sous l'autre sinon — comme les caisses dollars et francs.
class _CurrencyPair extends StatelessWidget {
  final List<Widget> children;

  const _CurrencyPair({required this.children});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const gap = AppDimensions.spacingM;
      final sideBySide =
          children.length > 1 &&
          constraints.maxWidth >= AppBreakpoints.sideBySideMin;
      if (!sideBySide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [for (final child in children) Expanded(child: child)],
      );
    },
  );
}
