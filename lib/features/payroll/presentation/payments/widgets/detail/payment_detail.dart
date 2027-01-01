import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_regularize.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_agent_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_banner.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_cash_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_circuit_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_declaration_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_lines_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_refusal_notice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La page d'un paiement (R8 à R15) : bandeau, circuit, espèces en caisse,
/// lignes par agent. Un versement d'avant la v2 n'a ni numéro ni circuit.
class PaymentDetail extends StatelessWidget {
  final PayrollPaymentsState state;
  final PaymentActions actions;
  final double width;
  final bool online;
  final ValueChanged<String> onOpenRecord;

  const PaymentDetail({
    super.key,
    required this.state,
    required this.actions,
    required this.width,
    required this.online,
    required this.onOpenRecord,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = actions.cubit;
    final entry = state.open;
    if (entry == null) {
      return EteeloEmptyResult(
        medallionIcon: Icons.payments_outlined,
        label: l10n.payrollPaymentsNotFoundTitle,
        description: l10n.payrollPaymentsNotFoundHint,
        primaryAction: KubaButton(
          label: l10n.payrollPaymentsBack,
          icon: Icons.arrow_back_rounded,
          height: AppDimensions.minTouchTarget,
          onPressed: cubit.closePayment,
        ),
      );
    }
    final payment = entry.payment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, block) in [
          PaymentBanner(
            entry: entry,
            width: width,
            sending: state.sending.contains(entry.id),
            onBack: cubit.closePayment,
          ),
          if (payment != null) ...[
            if (PaymentRefusalNotice.refusalOf(payment).$1)
              PaymentRefusalNotice(
                payment: payment,
                onCompare: () => actions.compare(payment),
              ),
            if (payment.isDeclaration)
              PaymentDeclarationCard(
                entry: entry,
                gestures: actions.gesturesOf(entry),
                onOpenProof: (proof) => actions.documents.proof(payment, proof),
              )
            else
              PaymentCircuitCard(
                entry: entry,
                gestures: actions.gesturesOf(entry),
              ),
            if (entry.status == PayrollPaymentStatus.submitted ||
                entry.status == PayrollPaymentStatus.approved)
              _cash(l10n, entry),
          ],
          _lines(context, entry),
        ].indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: EtRiseIn(delay: etCascadeDelay(index), child: block),
          ),
      ],
    );
  }

  Widget _cash(AppLocalizations l10n, PayrollPaymentEntry entry) =>
      PaymentCashCard(
        forecast: PayrollCashForecast.ofEntry(
          state.ledger,
          entry,
          balanceInCents: state.cash[entry.currency],
        ),
        action:
            entry.status == PayrollPaymentStatus.approved &&
                actions.hasCashLeft(entry)
            ? Tooltip(
                message: online
                    ? l10n.payrollPaymentsActionSheet
                    : l10n.payrollPaymentsNeedsNetwork,
                child: KubaButton(
                  label: l10n.payrollPaymentsActionSheet,
                  icon: Icons.print_outlined,
                  tone: KubaButtonTone.outline,
                  quietWhenDisabled: true,
                  height: AppDimensions.minTouchTarget,
                  onPressed: online
                      ? () => actions.documents.signatureSheet(entry)
                      : null,
                ),
              )
            : null,
      );

  Widget _lines(BuildContext context, PayrollPaymentEntry entry) => DashPager(
    total: entry.lines.length,
    question: entry.id,
    builder: (from, to) => PaymentLinesTable(
      entry: entry,
      lines: entry.lines.sublist(from, to),
      snapshot: state.snapshot,
      book: state.book,
      onOpen: (line) => PaymentAgentWindow.show(
        context,
        PaymentAgentWindow(
          cubit: actions.cubit,
          entryId: entry.id,
          staffMemberId: line.staffMemberId,
          onCancelPayout: actions.paymentContext.rights.canWrite
              ? actions.cancelPayout
              : null,
          onOpenRecord: onOpenRecord,
        ),
      ),
    ),
  );
}
