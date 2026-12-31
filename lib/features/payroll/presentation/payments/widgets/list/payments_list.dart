import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_overview.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payments_question.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_regularize.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/dialogs/payment_received_popin.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_filters.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_month_notices.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_month_tools.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_received_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_regularize_band.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_states.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/list/payments_table.dart';

/// Sous le bandeau de la liste : l'argent à régulariser, les outils du mois,
/// les filtres, puis les paiements ou les agents.
class PaymentsList extends StatelessWidget {
  final PayrollPaymentsState state;
  final PaymentActions actions;
  final VoidCallback? onCreate;
  final VoidCallback onReopen;
  final VoidCallback onOpenStaff;

  const PaymentsList({
    super.key,
    required this.state,
    required this.actions,
    required this.onCreate,
    required this.onReopen,
    required this.onOpenStaff,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = actions.cubit;
    final question = state.question;
    final rights = actions.paymentContext.rights;
    final entries = state.overview.visible(
      question,
      labelOf: (entry) => PayrollPaymentLabels.title(context, entry),
      nameOf: state.nameOf,
    );
    final received = state.overview.received(
      question.month,
      search: question.search,
      nameOf: state.nameOf,
    );
    final agents = question.view == PayrollPaymentsView.agents;
    final refused = state.toRegularize;
    final view = state.monthView;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in [
          if (refused.isNotEmpty)
            PaymentsRegularizeBand(
              refused: refused,
              nameOf: state.nameOf,
              onReattach: rights.canWrite ? actions.reattach : null,
              onRemove: rights.canWrite ? actions.remove : null,
            ),
          if (view != null && PaymentsMonthNotices.shows(view))
            PaymentsMonthNotices(
              view: view,
              snapshot: state.snapshot,
              nameOf: state.nameOf,
              onDismissRefused: rights.canWrite
                  ? () => actions.dismissRefusedDeductions(view)
                  : null,
            ),
          if (view != null)
            PaymentsMonthTools(
              view: view,
              canManage: rights.canManage,
              onReopen: onReopen,
              onStatement: () => actions.documents.statement(view.month),
              onPayslips: () => actions.documents.payslips(view.month),
              onSendPayslips: actions.payslips.open,
            ),
          PaymentsFilters(
            state: state,
            cubit: cubit,
            paymentCount: state.overview.inPeriod(question.month).length,
            agentCount: {
              for (final row in state.overview.received(
                question.month,
                nameOf: state.nameOf,
              ))
                row.staffMemberId.toLowerCase(),
            }.length,
          ),
          if (agents ? received.isEmpty : entries.isEmpty)
            PaymentsEmpty(
              state: state,
              onClear: () =>
                  cubit.ask(PayrollPaymentsQuestion(view: question.view)),
              onCreate: onCreate,
              onOpenStaff: onOpenStaff,
            )
          else if (agents)
            DashPager(
              key: const ValueKey('agents'),
              total: received.length,
              question: question,
              builder: (from, to) => PaymentsReceivedTable(
                rows: received.sublist(from, to),
                all: received,
                snapshot: state.snapshot,
                onOpen: (row) => _openReceived(context, row),
              ),
            )
          else
            DashPager(
              key: const ValueKey('payments'),
              total: entries.length,
              range: (l10n, from, to, total) =>
                  l10n.payrollPaymentsRange('$from', '$to', '$total'),
              question: question,
              builder: (from, to) => PaymentsTable(
                entries: entries.sublist(from, to),
                sending: state.sending,
                lit: state.lit,
                onOpen: (entry) => cubit.openPayment(entry.id),
              ),
            ),
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: EtRiseIn(delay: etCascadeDelay(index), child: block),
          ),
      ],
    );
  }

  Future<void> _openReceived(
    BuildContext context,
    PayrollReceivedByAgent row,
  ) async {
    final id = await PaymentReceivedPopin.show(
      context,
      PaymentReceivedPopin(
        row: row,
        name: state.nameOf(row.staffMemberId),
        month: state.question.month,
      ),
    );
    if (id != null) actions.cubit.openPayment(id);
  }
}
