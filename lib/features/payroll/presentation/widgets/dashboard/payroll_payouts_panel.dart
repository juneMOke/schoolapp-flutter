import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_chart_tones.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_month_columns.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Versements des derniers mois » : le net de chaque mois tenu, payé,
/// reporté, non payé ou pas encore versé.
class PayrollPayoutsPanel extends StatelessWidget {
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;

  /// Les mois déjà lus, du plus ancien au plus récent.
  final List<PayrollDashboardMonth> known;
  final ValueChanged<String> onOpenMonth;

  const PayrollPayoutsPanel({
    super.key,
    required this.dashboard,
    required this.section,
    required this.known,
    required this.onOpenMonth,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final months = PayrollDashboardReading.chart(known, dashboard.month);
    final hint = AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa);
    return ExpenseOverviewPanel(
      icon: Icons.payments_outlined,
      tone: AppColors.vertSavane,
      toneSoft: AppColors.gestureOkSoft,
      title: l10n.payrollTbPayoutsTitle,
      subtitle: _subtitle(l10n),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PayrollMonthColumns(
            columns: [
              for (final month in months) _column(context, l10n, month),
            ],
            onOpen: (index) => onOpenMonth(months[index].month),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.lg,
            runSpacing: AppSpacing.sm,
            children: [
              DashLegend(
                entries: [
                  (
                    label: l10n.payrollDashPaid,
                    color: PayrollChartTones.paid,
                    count: null,
                  ),
                  (
                    label: l10n.payrollDashUnpaid,
                    color: PayrollChartTones.unpaid,
                    count: null,
                  ),
                  (
                    label: l10n.payrollTbDeferred,
                    color: PayrollChartTones.deferred,
                    count: null,
                  ),
                  (
                    label: l10n.payrollDashNotYet,
                    color: PayrollChartTones.notYetSoft,
                    count: null,
                  ),
                ],
              ),
              Text(l10n.payrollTbPayoutsHint, style: hint),
            ],
          ),
        ],
      ),
    );
  }

  String _subtitle(AppLocalizations l10n) {
    final progress = section.progress;
    if (dashboard.status == PayrollMonthStatus.submitted) {
      return l10n.payrollTbPayoutsSubmitted;
    }
    if (!dashboard.isValidated) return l10n.payrollTbPayoutsDraft;
    if (progress == null) return l10n.payrollDashNotTrackedKpi;
    return l10n.payrollTbPayoutsPaid(
      PayrollLabels.money(progress.paidInCents, section.currency),
      PayrollLabels.money(progress.totalInCents, section.currency),
      progress.settledCount,
    );
  }

  PayrollMonthColumn _column(
    BuildContext context,
    AppLocalizations l10n,
    PayrollDashboardMonth month,
  ) {
    final currency = section.currency;
    final net = month.byCurrency[currency];
    String line(String label, int cents) =>
        '$label ${PayrollLabels.money(cents, currency)}';
    return PayrollMonthColumn(
      label: PayrollDashboardLabels.monthShort(l10n, month.month),
      title: PayrollDashboardLabels.monthTitle(context, month.month),
      selected: month.month == dashboard.month,
      value: net == null || net.totalInCents == 0
          ? l10n.payrollNoValue
          : ExpenseOverviewLabels.shortMoney(
              context,
              net.totalInCents,
              currency,
            ),
      parts: [
        (net?.paidInCents ?? 0, PayrollChartTones.paid),
        (net?.deferredInCents ?? 0, PayrollChartTones.deferred),
        (net?.unpaidInCents ?? 0, PayrollChartTones.unpaid),
        (net?.notYetInCents ?? 0, PayrollChartTones.notYetSoft),
      ],
      lines: [
        if (net == null || net.totalInCents == 0)
          month.tracked
              ? l10n.payrollTbMonthNoAmount
              : l10n.payrollDashNotTrackedKpi
        else ...[
          if (net.paidInCents > 0) line(l10n.payrollDashPaid, net.paidInCents),
          if (net.unpaidInCents > 0)
            line(l10n.payrollDashUnpaid, net.unpaidInCents),
          if (net.deferredInCents > 0)
            line(l10n.payrollTbDeferred, net.deferredInCents),
          if (net.notYetInCents > 0)
            line(l10n.payrollDashStatusToDisburse, net.notYetInCents),
        ],
      ],
    );
  }
}
