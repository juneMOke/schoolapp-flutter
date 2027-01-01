import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_marks.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_card.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_agent_situation.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_chart_tones.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_month_columns.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le corps du bulletin : les retenues ligne par ligne, puis les derniers
/// mois. Le total vient du serveur ; le détail, de la tablette — un écart se
/// dit.
class PayrollAgentWindowBody extends StatelessWidget {
  final String month;
  final String currency;
  final PayrollDashboardRow row;
  final List<String> months;

  const PayrollAgentWindowBody({
    super.key,
    required this.month,
    required this.currency,
    required this.row,
    required this.months,
  });

  String _money(int cents) => PayrollLabels.money(cents, currency);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final agents = context.watch<PayrollDashboardAgentsCubit>().state;
    final own = agents.monthOf(row.staffMemberId, month);
    final line = own?.line.currency == currency ? own!.line : null;
    final recent = [
      for (final month in months)
        (month: month, own: agents.monthOf(row.staffMemberId, month)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        AgentWindowCard(
          icon: Icons.highlight_off_rounded,
          title: l10n.payrollTbDeductions,
          trailing: PayrollDashTable.figure(
            row.deductionsInCents == 0
                ? l10n.payrollTbDeductionsNoneShort
                : PayrollDashboardLabels.minus(row.deductionsInCents, currency),
            color: row.deductionsInCents == 0
                ? AppColors.textMutedAa
                : AppColors.error,
            strong: true,
          ),
          child: _deductions(context, l10n, line),
        ),
        if (row.arrearsInCents > 0)
          EteeloNotice.warning(
            l10n.payrollTbAgentArrears(_money(row.arrearsInCents)),
          ),
        if (recent.any((entry) => entry.own != null))
          AgentWindowCard(
            icon: Icons.grid_view_rounded,
            title: l10n.payrollTbRecentMonths,
            child: PayrollMonthColumns(
              plotHeight: AppDimensions.payrollTbPlotAgent,
              columns: [
                for (final entry in recent)
                  _column(context, l10n, entry.month, entry.own),
              ],
            ),
          ),
      ],
    );
  }

  Widget _deductions(
    BuildContext context,
    AppLocalizations l10n,
    PayrollLine? line,
  ) {
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    if (row.deductionsInCents == 0) {
      return Text(l10n.payrollTbDeductionsNone, style: muted);
    }
    if (line == null) return Text(l10n.payrollTbDetailMissing, style: muted);
    final parts = _parts(l10n, line);
    final sum = parts.fold(0, (sum, part) => sum + part.cents);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, part) in parts.indexed) ...[
          if (index > 0) const Divider(height: 1, color: AppColors.border),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: _part(context, part),
          ),
        ],
        if (sum != row.deductionsInCents) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.payrollTbDetailStale, style: muted),
        ],
      ],
    );
  }

  Widget _part(
    BuildContext context,
    ({String label, String? detail, int cents}) part,
  ) => MergeSemantics(
    child: Row(
      spacing: AppSpacing.md,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                part.label,
                style: AppTypography.finance.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (part.detail case final detail?)
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          width: PayrollWindow.isNarrow(context)
              ? AppDimensions.payrollTbGaugePhone
              : AppDimensions.payrollTbGauge,
          child: DashBar(
            value: PayrollDashboardReading.percentOf(
              part.cents,
              row.deductionsInCents,
            ),
            color: AppColors.error,
          ),
        ),
        PayrollDashTable.figure(
          PayrollDashboardLabels.minus(part.cents, currency),
          color: AppColors.error,
          strong: true,
        ),
      ],
    ),
  );

  List<({String label, String? detail, int cents})> _parts(
    AppLocalizations l10n,
    PayrollLine line,
  ) {
    final d = line.deductions;
    final days = PayrollLabels.attendanceDays(l10n, d);
    return [
      if (d.absenceInCents > 0)
        (
          label: l10n.payrollTbPartAbsence,
          detail: days?.value,
          cents: d.absenceInCents,
        ),
      if (d.iprInCents + d.cnssInCents > 0)
        (
          label: l10n.payrollTbPartLegal,
          detail: [
            if (d.iprInCents > 0) l10n.payrollTbIpr(_money(d.iprInCents)),
            if (d.cnssInCents > 0) l10n.payrollTbCnss(_money(d.cnssInCents)),
          ].join(' · '),
          cents: d.iprInCents + d.cnssInCents,
        ),
      if (d.childcareInCents > 0)
        (
          label: l10n.payrollTbChildcareLong,
          detail: null,
          cents: d.childcareInCents,
        ),
      for (final custom in d.custom)
        if (custom.takenInCents > 0)
          (label: custom.label, detail: null, cents: custom.takenInCents),
      for (final advance in line.advances)
        if (advance.takenInCents > 0)
          (
            label: l10n.payrollTbAdvanceTaken,
            detail: l10n.payrollTbInstallment(
              advance.rank,
              advance.installments,
            ),
            cents: advance.takenInCents,
          ),
    ];
  }

  PayrollMonthColumn _column(
    BuildContext context,
    AppLocalizations l10n,
    String month,
    PayrollAgentMonth? own,
  ) {
    final selected = month == this.month;
    final sameCurrency = own != null && own.line.currency == currency;
    // Le mois affiché porte les chiffres du serveur, comme le haut de la
    // fenêtre : la tablette n'a pas toujours fini de les recevoir.
    final net = selected
        ? row.netInCents
        : sameCurrency
        ? own.line.netInCents
        : 0;
    // Rien n'est dû tant que le mois n'est pas validé.
    final left = sameCurrency && own.isLocked ? own.remainingInCents : 0;
    return PayrollMonthColumn(
      label: PayrollDashboardLabels.monthShort(l10n, month),
      title: PayrollDashboardLabels.monthTitle(context, month),
      selected: selected,
      value: net == 0 ? l10n.payrollNoValue : _money(net),
      parts: [
        (left, PayrollChartTones.unpaid),
        (
          net - left,
          selected
              ? AppColors.terreCuite
              : own != null && own.isLocked
              ? PayrollChartTones.paid
              : PayrollChartTones.notYetSoft,
        ),
      ],
      lines: [
        if (net > 0) '${l10n.payrollDashColNet} ${_money(net)}',
        if (left > 0) '${l10n.payrollDashColRemaining} ${_money(left)}',
      ],
    );
  }
}
