import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_arrival.dart';
import 'package:school_app_flutter/core/components/states/dashboard_offline_note.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/dashboard_situation_note.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_dashboard_reading.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_agents_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_circuit_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_cost_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_debts_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_loans_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_payouts_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_staff_panel.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_todo_tiles.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_agent_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_debt_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/window/payroll_loan_popin.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'écran prêt, dans l'ordre où l'on se pose les questions : où va
/// l'argent, où en est la paie, ce qui reste à traiter, les derniers mois,
/// puis agent par agent.
class PayrollDashboardContent extends StatelessWidget {
  final PayrollDashboardState state;
  final PayrollDashboard dashboard;
  final PayrollDashboardCurrency section;

  const PayrollDashboardContent({
    super.key,
    required this.state,
    required this.dashboard,
    required this.section,
  });

  VoidCallback _to(BuildContext context, String address) =>
      () => PayrollDashboardLinks.go(context, address);

  /// Le bouton de l'étape en cours, selon ce que ce compte peut faire (U14).
  VoidCallback? _stepAction(BuildContext context, PayrollCircuitStep step) {
    bool allows(ModuleAccess access) =>
        PermissionGate.allowsAccess(context, access);
    final payments = PayrollDashboardLinks.payments(dashboard.month);
    return switch (step) {
      PayrollCircuitStep.attendance =>
        allows(const ModuleAccess([Perm.hrAttendanceRead]))
            ? _to(context, PayrollDashboardLinks.presenceRecap(dashboard.month))
            : null,
      PayrollCircuitStep.prepared || PayrollCircuitStep.paid =>
        allows(kPayrollWriteAccess) ? _to(context, payments) : null,
      PayrollCircuitStep.validated =>
        allows(kPayrollManageAccess) ? _to(context, payments) : null,
    };
  }

  void _openAgent(BuildContext context, PayrollDashboardRow row) => unawaited(
    showPayrollAgentWindow(
      context,
      PayrollAgentWindowRequest(
        dashboard: dashboard,
        section: section,
        staffMemberId: row.staffMemberId,
        months: [
          for (final month in PayrollDashboardReading.chart(
            state.months,
            dashboard.month,
          ))
            month.month,
        ],
        onDetail: (row) => PayrollDashboardLinks.go(
          context,
          PayrollDashboardLinks.record(row.staffMemberId, dashboard.month),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PayrollDashboardCubit>();
    final agents = context.watch<PayrollDashboardAgentsCubit>().state;
    final rows = {for (final row in section.rows) row.staffMemberId: row};
    String? jobOf(String id) => rows[id]?.jobTitle ?? agents.jobOf(id);
    final currency = section.currency;
    final settle = _to(context, PayrollDashboardLinks.arrears());
    final manage = _to(context, PayrollDashboardLinks.advances());
    final situation = DateTime.tryParse(dashboard.situationAt);
    final blocks = [
      PayrollCostPanel(section: section),
      PayrollCircuitPanel(
        dashboard: dashboard,
        section: section,
        actionOf: (step) => _stepAction(context, step),
      ),
      PayrollTodoTiles(
        dashboard: dashboard,
        section: section,
        onSettle: settle,
        onAdvances: manage,
        onRecap: _stepAction(context, PayrollCircuitStep.attendance),
      ),
      PayrollPayoutsPanel(
        dashboard: dashboard,
        section: section,
        known: state.months,
        onOpenMonth: (month) => unawaited(cubit.showMonth(month)),
      ),
      PayrollLoansPanel(
        advances: PayrollDashboardReading.advances(dashboard, currency),
        onManage: manage,
        onOpen: (advance) => unawaited(
          PayrollLoanPopin.show(
            context,
            PayrollLoanPopin(
              advance: advance,
              payout: agents.payoutOf(advance.advanceId),
              onManage: manage,
            ),
          ),
        ),
      ),
      PayrollDebtsPanel(
        debts: PayrollDashboardReading.debts(dashboard, currency),
        jobOf: jobOf,
        onSettle: settle,
        onOpen: (debt) => unawaited(
          PayrollDebtPopin.show(
            context,
            PayrollDebtPopin(
              debt: debt,
              jobTitle: jobOf(debt.staffMemberId),
              onSettle: _to(
                context,
                PayrollDashboardLinks.arrears(
                  staffMemberId: debt.staffMemberId,
                ),
              ),
            ),
          ),
        ),
      ),
      if (dashboard.tracked)
        PayrollStaffPanel(
          state: state,
          dashboard: dashboard,
          section: section,
          onOpen: (row) => _openAgent(context, row),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        if (dashboard.fromCache)
          DashboardOfflineNote(
            message: l10n.payrollTbOffline(
              situation == null
                  ? l10n.payrollNoValue
                  : PayrollLabels.moment(context, situation),
            ),
          ),
        if (!dashboard.tracked)
          EteeloNotice.warning(l10n.payrollDashNotTracked),
        for (final (index, block) in blocks.indexed)
          DashboardArrival(index: index, child: block),
        if (situation != null && !dashboard.fromCache)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: DashboardSituationNote(
              at: situation,
              onRefresh: () => unawaited(cubit.refresh()),
            ),
          ),
      ],
    );
  }
}
