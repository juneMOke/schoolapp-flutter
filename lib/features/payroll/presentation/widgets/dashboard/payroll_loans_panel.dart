import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_text_link.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/common/expense_overview_panel.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_pager.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_loans_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum PayrollLoanFilter {
  ongoing,
  settled,
  all;

  bool keeps(PayrollDashboardAdvance advance) => switch (this) {
    ongoing => advance.phase.isOngoing,
    settled => advance.phase == PayrollAdvancePhase.settled,
    all => true,
  };
}

/// « Prêts et avances » : qui rembourse, ce qui reste, ce que le mois retient.
class PayrollLoansPanel extends StatefulWidget {
  /// Dans l'ordre de l'écran : en cours d'abord, plus gros reste d'abord.
  final List<PayrollDashboardAdvance> advances;
  final VoidCallback onManage;
  final ValueChanged<PayrollDashboardAdvance> onOpen;

  const PayrollLoansPanel({
    super.key,
    required this.advances,
    required this.onManage,
    required this.onOpen,
  });

  @override
  State<PayrollLoansPanel> createState() => _PayrollLoansPanelState();
}

class _PayrollLoansPanelState extends State<PayrollLoansPanel> {
  PayrollLoanFilter _filter = PayrollLoanFilter.ongoing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ongoing = widget.advances.where(PayrollLoanFilter.ongoing.keeps);
    final rows = widget.advances.where(_filter.keeps).toList();
    return ExpenseOverviewPanel(
      icon: Icons.volunteer_activism_outlined,
      tone: AppColors.gestureWarn,
      toneSoft: AppColors.gestureWarnSoft,
      title: l10n.payrollTbLoansTitle,
      subtitle: ongoing.isEmpty
          ? l10n.payrollDashAdvancesEmpty
          : l10n.payrollTbLoansHint(
              {for (final advance in ongoing) advance.staffMemberId}.length,
              PayrollDashboardLabels.sums(
                ongoing.map((a) => (a.remainingInCents, a.currency)),
              ),
            ),
      action: Wrap(
        spacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SegmentedTabFilter<PayrollLoanFilter>(
            semanticsLabel: l10n.payrollTbLoansTitle,
            style: const SegmentedTabFilterStyle(
              selectedBackgroundColor: AppColors.bleuArdoise,
              minimumTapTarget: AppDimensions.minTouchTarget,
            ),
            selected: _filter,
            onSelected: (filter) => setState(() => _filter = filter),
            options: [
              for (final filter in PayrollLoanFilter.values)
                SegmentedTabOption(
                  value: filter,
                  label: switch (filter) {
                    PayrollLoanFilter.ongoing => l10n.payrollDashFilterOngoing,
                    PayrollLoanFilter.settled => l10n.payrollDashFilterSettled,
                    PayrollLoanFilter.all => l10n.payrollFilterAll,
                  },
                ),
            ],
          ),
          EteeloTextLink(
            label: l10n.payrollDashManage,
            trailingIcon: Icons.arrow_forward_rounded,
            onPressed: widget.onManage,
          ),
        ],
      ),
      child: rows.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                _filter == PayrollLoanFilter.settled
                    ? l10n.payrollTbLoansNoneSettled
                    : l10n.payrollTbLoansNone,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : PayrollDashPager(
              total: rows.length,
              question: _filter,
              builder: (from, to) => PayrollLoansTable(
                // Un filtre rejoue la cascade des lignes (M4).
                key: ValueKey((_filter, from)),
                rows: rows.sublist(from, to),
                onOpen: widget.onOpen,
              ),
            ),
    );
  }
}
