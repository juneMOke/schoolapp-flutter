import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_band.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_kpi_card_data.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_dashboard_tones.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_stats_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les quatre chiffres clés (DEP-06), **une ligne par devise**, jamais
/// additionnées : décaissé, engagé non payé, leur total (avec sa tendance),
/// et le reste à payer — un stock, toutes dates confondues.
class ExpenseDashboardKpiBand extends StatelessWidget {
  final ExpenseStatsDashboard dashboard;

  const ExpenseDashboardKpiBand({super.key, required this.dashboard});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blocks = dashboard.currencies;
    final backlog = [
      for (final line in dashboard.backlog)
        (currency: line.currency, amount: line.tally.amount),
    ];
    final oldest = dashboard.oldestApproved;
    final backlogCount = dashboard.backlog.fold<int>(
      0,
      (sum, line) => sum + line.tally.count,
    );

    return EteeloKpiBand(
      cards: [
        _card(
          label: l10n.expenseKpiDisbursed,
          amounts: ExpenseStatsText.of(blocks, (b) => b.disbursed),
          accent: AppColors.terreCuite,
          accentSoft: AppColors.terreCuiteSoft,
          icon: Icons.payments_outlined,
          background: ExpenseDashboardTones.paveTotal,
          subline: l10n.expenseDayCount(_count(blocks, (b) => b.disbursed)),
        ),
        _card(
          label: l10n.expenseKpiCommitted,
          amounts: ExpenseStatsText.of(blocks, (b) => b.committed),
          accent: AppColors.feeStatusPartial,
          accentSoft: AppColors.feeStatusPartialSoft,
          icon: Icons.verified_outlined,
          background: ExpenseDashboardTones.paveRestant,
          subline: l10n.expenseKpiApprovedCount(
            _count(blocks, (b) => b.committed),
          ),
        ),
        _card(
          label: l10n.expenseKpiTotal,
          amounts: ExpenseStatsText.of(blocks, (b) => b.total),
          accent: AppColors.bleuArdoise,
          accentSoft: AppColors.bleuArdoiseSoft,
          icon: Icons.account_balance_wallet_outlined,
          background: ExpenseDashboardTones.paveEnregistrees,
          subline: _trend(context, l10n, blocks),
        ),
        _card(
          label: l10n.expenseKpiBacklog,
          amounts: backlog,
          accent: DashboardSense.manquant,
          accentSoft: AppColors.feeStatusDueSoft,
          icon: Icons.schedule,
          background: ExpenseDashboardTones.paveReste,
          subline: backlogCount == 0 || oldest == null
              ? l10n.expenseKpiBacklogNone
              : l10n.expenseKpiBacklogOldest(
                  MaterialLocalizations.of(
                    context,
                  ).formatMediumDate(oldest.expenseDate),
                ),
        ),
      ],
    );
  }

  static EteeloKpiCardData _card({
    required String label,
    required List<ExpenseStatsAmount> amounts,
    required Color accent,
    required Color accentSoft,
    required IconData icon,
    required Color background,
    required String? subline,
  }) => EteeloKpiCardData(
    label: label,
    valueLines: ExpenseStatsText.lines(amounts),
    accent: accent,
    accentSoft: accentSoft,
    icon: icon,
    filledBackground: background,
    filledSecondaryInk: DashboardTones.encreSecondeValeur(accent),
    subline: subline,
  );

  static int _count(
    List<ExpenseStatsCurrencyBlock> blocks,
    ExpenseStatsTally Function(ExpenseStatsCurrencyBlock) pick,
  ) => blocks.fold(0, (sum, b) => sum + pick(b).count);

  /// « USD −12 % · CDF +3 % vs 1 nov. – 22 nov. » : la tendance de chaque
  /// devise qui en a une, contre la plage que le serveur a comparée. Sans
  /// aucun pourcentage, la raison du serveur ; sinon rien.
  static String? _trend(
    BuildContext context,
    AppLocalizations l10n,
    List<ExpenseStatsCurrencyBlock> blocks,
  ) {
    final withPercent = [
      for (final b in blocks)
        if (b.trend.percent != null) b,
    ];
    final previous = withPercent.isEmpty
        ? null
        : withPercent.first.trend.previous;
    if (withPercent.isNotEmpty && previous != null) {
      final trends = withPercent
          .map(
            (b) => l10n.expenseTrendCurrency(
              b.currency,
              ExpenseStatsText.signed(b.trend.percent!),
            ),
          )
          .join(' · ');
      return l10n.expenseTrendVersus(
        trends,
        ExpenseStatsText.shortDay(context, previous.from),
        ExpenseStatsText.shortDay(context, previous.to),
      );
    }
    final gap = blocks
        .map((b) => b.trend.gap)
        .firstWhere((g) => g != null, orElse: () => null);
    return switch (gap) {
      ExpenseStatsTrendGap.notStarted => l10n.expenseTrendNotStarted,
      ExpenseStatsTrendGap.beforeSchoolYear =>
        l10n.expenseTrendBeforeSchoolYear,
      ExpenseStatsTrendGap.previousPeriodEmpty =>
        l10n.expenseTrendPreviousEmpty,
      null => null,
    };
  }
}
