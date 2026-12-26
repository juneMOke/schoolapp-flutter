import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/widgets/overview/fin_dash_point_card.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_todo.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où mènent les points.
class ExpenseTodoActions {
  final VoidCallback onRequests;
  final VoidCallback onVisa;
  final VoidCallback? onSalaries;

  /// Ouvre le Registre sur ces dépenses, sous ce libellé.
  final void Function(Set<String> ids, String label, {String? currency})
  onExpenses;

  const ExpenseTodoActions({
    required this.onRequests,
    required this.onVisa,
    required this.onSalaries,
    required this.onExpenses,
  });
}

/// Les points du serveur, dans son ordre, mis en mots.
class ExpenseTodoPoints {
  final AppLocalizations l10n;
  final ExpenseOverview overview;
  final ExpenseTodoActions actions;

  const ExpenseTodoPoints(this.l10n, this.overview, this.actions);

  List<FinDashPoint> build() => [
    for (final todo in overview.todo) ..._points(todo),
  ];

  List<FinDashPoint> _points(ExpenseOverviewTodo t) {
    final amounts = ExpenseOverviewLabels.amounts(t.byCurrency);
    final days = t.oldestDays ?? 0;
    return switch (t.code) {
      ExpenseTodoCode.pendingLate => [
        _point(
          t,
          Icons.schedule,
          l10n.depTdbPendingLate(t.count),
          l10n.depTdbPendingLateBody(days, amounts),
          l10n.subMenuExpenseQueue,
          actions.onRequests,
        ),
      ],
      ExpenseTodoCode.flagged => [
        _expenses(
          t,
          Icons.flag_outlined,
          l10n.depTdbFlaggedPoint(t.count),
          l10n.depTdbFlaggedBody(amounts),
          l10n.depTdbActSee,
        ),
      ],
      ExpenseTodoCode.toVisa => [
        _point(
          t,
          Icons.approval_outlined,
          l10n.depTdbToVisa(t.count),
          l10n.depTdbToVisaBody(days),
          l10n.depTdbActToVisa,
          actions.onVisa,
        ),
      ],
      ExpenseTodoCode.approvedLate => [
        _expenses(
          t,
          Icons.how_to_reg_outlined,
          l10n.depTdbApprovedLate(t.count),
          l10n.depTdbApprovedLateBody(amounts),
          l10n.depTdbActSee,
        ),
      ],
      ExpenseTodoCode.salariesDue => [
        _point(
          t,
          Icons.groups_outlined,
          l10n.depTdbSalariesDue(amounts),
          l10n.depTdbSalariesDueBody(t.count),
          actions.onSalaries == null ? null : l10n.subMenuExpenseSalaries,
          actions.onSalaries,
        ),
      ],
      ExpenseTodoCode.paidWithoutFunds => [
        _expenses(
          t,
          Icons.warning_amber_rounded,
          l10n.depTdbNoFunds(t.count),
          l10n.depTdbNoFundsBody,
          l10n.depTdbActCheck,
        ),
      ],
      ExpenseTodoCode.selfApproved => [
        _expenses(
          t,
          Icons.person_outline,
          l10n.depTdbSelfApproved(t.count),
          l10n.depTdbSelfApprovedBody(amounts),
          l10n.depTdbActSee,
        ),
      ],
      // Une devise, un point : sa part et son montant sont les siens.
      ExpenseTodoCode.miscOver15 => [
        for (final e in t.byCurrency.entries)
          if (e.value.count > 0)
            _expenses(
              t,
              Icons.auto_awesome_outlined,
              l10n.depTdbMisc(
                overview.of(e.key)?.miscSharePercent ?? 0,
                ExpenseOverviewLabels.inline(l10n, e.key),
              ),
              l10n.depTdbMiscBody(
                ExpenseOverviewLabels.amounts({e.key: e.value}),
              ),
              l10n.depTdbActReclass,
              currency: e.key,
            ),
      ],
      ExpenseTodoCode.recurringDue => [
        _expenses(
          t,
          Icons.event_repeat_outlined,
          l10n.depTdbRecurring(t.count),
          t.oldestDays == null
              ? l10n.depTdbRecurringBody(amounts)
              : l10n.depTdbRecurringLateBody(days, amounts),
          l10n.depTdbActSee,
        ),
      ],
      ExpenseTodoCode.unusualAmount => [
        _expenses(
          t,
          Icons.query_stats_rounded,
          l10n.depTdbUnusual(t.count),
          l10n.depTdbUnusualBody(amounts),
          l10n.depTdbActCheck,
        ),
      ],
    };
  }

  FinDashPoint _expenses(
    ExpenseOverviewTodo t,
    IconData icon,
    String title,
    String body,
    String action, {
    String? currency,
  }) {
    final ids = t.expenseIds;
    return ids == null
        ? _point(t, icon, title, body, null, null)
        : _point(
            t,
            icon,
            title,
            body,
            action,
            () => actions.onExpenses(ids, title, currency: currency),
          );
  }

  FinDashPoint _point(
    ExpenseOverviewTodo t,
    IconData icon,
    String title,
    String body,
    String? action,
    VoidCallback? onTap,
  ) => FinDashPoint(
    icon: icon,
    tone: t.high ? AppColors.finDashPointRed : AppColors.finDashPointOcre,
    toneSoft: t.high
        ? AppColors.finDashPointRedSoft
        : AppColors.finDashPointOcreSoft,
    title: title,
    body: body,
    actionLabel: action,
    onTap: onTap,
  );
}
