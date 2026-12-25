import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/todo/expense_todo_points.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_point_card.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc B : ce qui attend un geste. Chaque point ouvre la liste qui le
/// compte ; un point absent ne compte rien.
class ExpenseTodoPanel extends StatelessWidget {
  final ExpenseOverview overview;
  final double width;
  final ExpenseTodoActions actions;

  const ExpenseTodoPanel({
    super.key,
    required this.overview,
    required this.width,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = ExpenseTodoPoints(l10n, overview, actions).build();
    final red = overview.todo.any((t) => t.high);
    final perRow = width >= AppBreakpoints.sideBySideMin
        ? 3
        : width >= AppBreakpoints.detailCompactMax
        ? 2
        : 1;
    return ResultsPanel(
      icon: Icons.checklist_rounded,
      tone: AppColors.finDashPointRed,
      toneSoft: AppColors.finDashPointRedSoft,
      title: l10n.depTdbTodo,
      subtitle: l10n.depTdbTodoHint,
      wash: red ? AppColors.finDashToProcessWash : null,
      child: points.isEmpty
          ? Text(
              l10n.depTdbTodoNone,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < points.length; i += perRow) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var j = i; j < i + perRow; j++) ...[
                          if (j > i) const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: j < points.length
                                ? DashboardArrival(
                                    index: j,
                                    child: FinDashPointCard(
                                      point: points[j],
                                      actionPlace:
                                          width >=
                                              AppBreakpoints.detailCompactMax
                                          ? FinDashPointAction.end
                                          : FinDashPointAction.below,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
