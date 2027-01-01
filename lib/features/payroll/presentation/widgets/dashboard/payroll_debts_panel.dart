import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_text_link.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_pager.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_debts_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Arriérés par salarié » : ce que l'école doit, du plus grand au plus petit.
class PayrollDebtsPanel extends StatelessWidget {
  final List<PayrollDebt> debts;
  final String? Function(String staffMemberId) jobOf;
  final VoidCallback onSettle;
  final ValueChanged<PayrollDebt> onOpen;

  const PayrollDebtsPanel({
    super.key,
    required this.debts,
    required this.jobOf,
    required this.onSettle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final total = PayrollDashboardLabels.sums(
      debts.map((debt) => (debt.cents, debt.currency)),
    );
    final agents = {for (final debt in debts) debt.staffMemberId}.length;
    return ExpenseOverviewPanel(
      icon: Icons.schedule_rounded,
      tone: AppColors.error,
      toneSoft: AppColors.finDashPointRedSoft,
      title: l10n.payrollDashArrearsTitle,
      subtitle: debts.isEmpty
          ? l10n.payrollTbDebtsNoneShort
          : l10n.payrollTbDebtsHint(total, agents),
      action: EteeloTextLink(
        label: l10n.payrollTbSettleLink,
        trailingIcon: Icons.arrow_forward_rounded,
        onPressed: onSettle,
      ),
      child: debts.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.payrollTbDebtsNone,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : PayrollDashPager(
              total: debts.length,
              question: debts,
              builder: (from, to) => PayrollDebtsTable(
                rows: debts.sublist(from, to),
                all: debts,
                total: total,
                agents: agents,
                jobOf: jobOf,
                onOpen: onOpen,
              ),
            ),
    );
  }
}
