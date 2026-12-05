import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_stats_text.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/dashboard/expense_insight_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois encarts de lecture (F55) : où part l'argent, ce qui reste à
/// régler (le stock, toutes dates), et ce qui se tient **à côté** du total —
/// demandes en attente, dépôts en banque, avances, déclarations à viser.
class ExpenseInsightsRow extends StatelessWidget {
  final ExpenseStatsDashboard dashboard;
  final Map<String, ExpenseType> types;

  /// « ce mois-ci » — la granularité, accordée.
  final String demonstrative;
  final VoidCallback onOpenRegister;

  const ExpenseInsightsRow({
    super.key,
    required this.dashboard,
    required this.types,
    required this.demonstrative,
    required this.onOpenRegister,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cards = [
      _whereMoneyGoes(l10n),
      _remaining(context, l10n),
      _aside(l10n),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppDimensions.spacingM;
        final fitsThree =
            constraints.maxWidth >=
            3 * AppDimensions.expenseInsightMinWidth + 2 * gap;
        final width = fitsThree
            ? ((constraints.maxWidth - 2 * gap) / 3).floorToDouble()
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: width, child: card),
          ],
        );
      },
    );
  }

  Widget _whereMoneyGoes(AppLocalizations l10n) {
    final lines = <String>[];
    for (final block in dashboard.currencies) {
      final top = block.byType.take(3).toList(growable: false);
      if (top.isEmpty) continue;
      final currency = ExpenseStatsText.currencyName(l10n, block.currency);
      final labels = top
          .map((s) => ExpenseStatsText.typeLabel(l10n, s, types))
          .join(', ');
      // Trois postes ou moins : ils font tout le total, un pourcentage
      // n'apprendrait rien.
      if (top.length == block.byType.length) {
        lines.add(l10n.expenseInsightWhereAll(currency, labels));
        continue;
      }
      final percent = top.fold<int>(0, (sum, s) => sum + s.sharePercent);
      lines.add(
        l10n.expenseInsightWhereCurrency(
          currency,
          labels,
          percent > 100 ? 100 : percent,
        ),
      );
    }
    return ExpenseInsightCard(
      icon: Icons.account_balance_wallet_outlined,
      accent: AppColors.terreCuite,
      accentSoft: AppColors.terreCuiteSoft,
      title: l10n.expenseInsightWhereTitle,
      body: lines.isEmpty
          ? l10n.expenseInsightWhereNone(demonstrative)
          : lines.join('\n'),
      actionLabel: l10n.expenseOpenRegister,
      onAction: onOpenRegister,
    );
  }

  Widget _remaining(BuildContext context, AppLocalizations l10n) {
    final oldest = dashboard.oldestApproved;
    if (!dashboard.hasBacklog || oldest == null) {
      return ExpenseInsightCard(
        icon: Icons.check_circle_outline,
        accent: AppColors.feeStatusPaid,
        accentSoft: AppColors.feeStatusPaidSoft,
        title: l10n.expenseInsightRemainingTitle,
        body: l10n.expenseInsightBacklogNone,
      );
    }
    final count = dashboard.backlog.fold<int>(
      0,
      (sum, line) => sum + line.tally.count,
    );
    final amounts = ExpenseStatsText.inline([
      for (final line in dashboard.backlog)
        (currency: line.currency, amount: line.tally.amount),
    ]);
    final oldestAmount = ExpenseStatsText.money(oldest.amount, oldest.currency);
    return ExpenseInsightCard(
      icon: Icons.schedule,
      accent: AppColors.feeStatusPartial,
      accentSoft: AppColors.feeStatusPartialSoft,
      title: l10n.expenseInsightRemainingTitle,
      body: l10n.expenseInsightBacklogBody(
        count,
        amounts,
        oldest.expenseNumber == null
            ? oldestAmount
            : l10n.expenseJoin(oldest.expenseNumber!, oldestAmount),
        MaterialLocalizations.of(context).formatMediumDate(oldest.expenseDate),
      ),
    );
  }

  Widget _aside(AppLocalizations l10n) {
    final blocks = dashboard.currencies;
    final pending = ExpenseStatsText.of(blocks, (b) => b.pending);
    final transfers = ExpenseStatsText.of(blocks, (b) => b.transfers);
    final advances = ExpenseStatsText.of(blocks, (b) => b.staffAdvances);
    bool any(List<ExpenseStatsAmount> list) => list.any((a) => a.amount != 0);
    final lines = [
      if (any(pending))
        l10n.expenseAsidePending(ExpenseStatsText.inline(pending)),
      if (any(transfers))
        l10n.expenseAsideTransfers(ExpenseStatsText.inline(transfers)),
      if (any(advances))
        l10n.expenseAsideAdvances(ExpenseStatsText.inline(advances)),
      if (dashboard.toVisa > 0 || dashboard.flagged > 0)
        l10n.expenseAsideVisa(dashboard.toVisa, dashboard.flagged),
    ];
    return ExpenseInsightCard(
      icon: Icons.more_horiz,
      accent: AppColors.bleuArdoise,
      accentSoft: AppColors.bleuArdoiseSoft,
      title: l10n.expenseInsightAsideTitle,
      body: lines.isEmpty ? l10n.expenseAsideNothing : lines.join('\n'),
    );
  }
}
