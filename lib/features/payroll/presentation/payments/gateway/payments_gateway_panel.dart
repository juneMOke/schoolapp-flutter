import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_links.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/actions/payment_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/gateway/payments_gateway.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_gestures.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_pills.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ce qu'un écran des Dépenses montre des paiements de la Paie.
enum PaymentsGate {
  /// Validations : à décider par la direction.
  approve,

  /// Validations, onglet des visas : déclarés, à vérifier.
  review,

  /// Dépenses salariales : validés, à verser.
  pay;

  bool shows(PayrollPaymentEntry entry) => switch (this) {
    approve => entry.status == PayrollPaymentStatus.submitted,
    review => entry.isPaid && entry.review == PayrollReviewStatus.toReview,
    pay => entry.status == PayrollPaymentStatus.approved,
  };

  Set<PayrollPaymentAction> get actions => switch (this) {
    approve => const {
      PayrollPaymentAction.approve,
      PayrollPaymentAction.reject,
    },
    review => const {
      PayrollPaymentAction.reviewConform,
      PayrollPaymentAction.reviewFlag,
    },
    pay => const {PayrollPaymentAction.disburse},
  };
}

/// Les paiements de la Paie posés dans un écran des Dépenses, avec les mêmes
/// gestes et les mêmes fenêtres que dans RH · Paie. Rien à montrer : rien.
class PaymentsGatewayPanel extends StatelessWidget {
  final PaymentsGate gate;

  const PaymentsGatewayPanel({super.key, required this.gate});

  @override
  Widget build(BuildContext context) {
    final cubit = PaymentsGateway.of(context);
    if (cubit == null) return const SizedBox.shrink();
    final online = context.watch<NetworkStatusCubit>().state;
    return BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
      builder: (context, state) {
        final entries = [
          for (final entry in state.overview.entries)
            if (gate.shows(entry)) entry,
        ];
        if (entries.isEmpty) return const SizedBox.shrink();
        final l10n = AppLocalizations.of(context)!;
        final actions = PaymentActions(context, cubit);
        final (title, hint) = switch (gate) {
          PaymentsGate.approve => (
            l10n.payrollGateApproveTitle,
            l10n.payrollGateApproveHint,
          ),
          PaymentsGate.review => (
            l10n.payrollGateReviewTitle,
            l10n.payrollGateReviewHint,
          ),
          PaymentsGate.pay => (
            l10n.payrollGateToPayTitle,
            l10n.payrollGateToPayHint,
          ),
        };
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: ResultsPanel(
            icon: Icons.payments_outlined,
            tone: AppColors.bleuArdoise,
            toneSoft: AppColors.finFeesIconBlueSoft,
            title: '$title · ${entries.length}',
            subtitle: hint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (index, entry) in entries.indexed) ...[
                  if (index > 0)
                    const Divider(
                      height: AppSpacing.xl,
                      color: AppColors.border,
                    ),
                  _Row(
                    key: ValueKey(entry.id),
                    entry: entry,
                    gestures: actions.gesturesOf(entry),
                    only: gate.actions,
                    sending: state.sending.contains(entry.id),
                    onSheet:
                        gate == PaymentsGate.pay && actions.hasCashLeft(entry)
                        ? (online
                              ? () => actions.documents.signatureSheet(entry)
                              : null)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  final PayrollPaymentEntry entry;
  final PaymentGestures gestures;
  final Set<PayrollPaymentAction> only;
  final bool sending;
  final VoidCallback? onSheet;

  const _Row({
    super.key,
    required this.entry,
    required this.gestures,
    required this.only,
    required this.sending,
    required this.onSheet,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String money(int cents) =>
        PayrollPaymentLabels.money(cents, entry.currency);
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        Text(
          PayrollPaymentLabels.title(context, entry),
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          [
            PayrollPaymentLabels.reference(l10n, entry),
            PayrollPaymentLabels.day(context, entry.day),
            l10n.payrollGateRow(
              l10n.payrollPaymentsAgentsCount(entry.lines.length),
              money(entry.shownInCents),
            ),
            if (entry.status == PayrollPaymentStatus.approved)
              l10n.payrollGateProgress(
                '${entry.paidStaffCount}',
                entry.lines.length,
                money(entry.remainingInCents),
              ),
          ].join(' · '),
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        PaymentPills(entry: entry, sending: sending),
      ],
    );
    final buttons = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        KubaButton(
          label: l10n.payrollGateOpen,
          icon: Icons.open_in_new_rounded,
          tone: KubaButtonTone.outline,
          height: AppDimensions.minTouchTarget,
          onPressed: () => PayrollLinks.go(
            context,
            AppRoutesNames.hrPayrollPaymentPath(entry.id),
          ),
        ),
        if (onSheet case final sheet?)
          KubaButton(
            label: l10n.payrollPaymentsActionSheet,
            icon: Icons.print_outlined,
            tone: KubaButtonTone.outline,
            height: AppDimensions.minTouchTarget,
            onPressed: sheet,
          ),
        PaymentGestureButtons(entry: entry, gestures: gestures, only: only),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < AppBreakpoints.sideBySideMin
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [texts, buttons],
            )
          : Row(
              spacing: AppSpacing.lg,
              children: [
                Expanded(child: texts),
                Flexible(child: buttons),
              ],
            ),
    );
  }
}
