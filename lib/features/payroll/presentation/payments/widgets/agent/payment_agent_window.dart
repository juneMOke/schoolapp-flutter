import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_agent_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_entry.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_agent_head.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_agent_tab.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/agent/payment_payout_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_agent_name.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/agent/payroll_calc_view.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_content.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_sheet.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

enum _Tab { payment, calc, payslip, tracking }

/// La fenêtre d'un agent sur un paiement (R14). ← et → passent d'un agent à
/// l'autre ; elle suit le cubit : un versement annulé s'y lit aussitôt.
class PaymentAgentWindow extends StatefulWidget {
  final PayrollPaymentsCubit cubit;
  final String entryId;
  final String staffMemberId;

  /// `null` : le compte ne verse pas.
  final ValueChanged<PayrollDisbursement>? onCancelPayout;

  /// Vers son dossier de paie.
  final ValueChanged<String> onOpenRecord;

  const PaymentAgentWindow({
    super.key,
    required this.cubit,
    required this.entryId,
    required this.staffMemberId,
    required this.onCancelPayout,
    required this.onOpenRecord,
  });

  static Future<void> show(BuildContext context, PaymentAgentWindow window) =>
      showKubaPopin<void>(context, window);

  @override
  State<PaymentAgentWindow> createState() => _PaymentAgentWindowState();
}

class _PaymentAgentWindowState extends State<PaymentAgentWindow> {
  late String _staff = widget.staffMemberId;
  _Tab _tab = _Tab.payment;

  void _step(PayrollPaymentEntry entry, int by) {
    final index = entry.lines.indexWhere((l) => l.staffMemberId == _staff) + by;
    if (index < 0 || index >= entry.lines.length) return;
    setState(() => _staff = entry.lines[index].staffMemberId);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
        bloc: widget.cubit,
        builder: (context, state) {
          final entry = state.overview.entry(widget.entryId);
          final line = entry?.line(_staff);
          if (entry == null || line == null) return _gone(context);
          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  _step(entry, -1),
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  _step(entry, 1),
            },
            child: Focus(
              autofocus: true,
              child: _window(context, state, entry, line),
            ),
          );
        },
      );

  Widget _gone(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopin(
      overtitle: l10n.payrollPaymentsTitle,
      title: l10n.payrollPaymentsNotFoundTitle,
      body: Text(l10n.payrollPaymentsNotFoundHint),
    );
  }

  Widget _window(
    BuildContext context,
    PayrollPaymentsState state,
    PayrollPaymentEntry entry,
    PayrollEntryLine line,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final member = state.snapshot.member(line.staffMemberId);
    final payment = PayrollAgentPayment.of(entry, line, state.ledger);
    final month = payment.month;
    final tabs = [
      _Tab.payment,
      if (month != null) ...[_Tab.calc, _Tab.payslip],
      if (entry.month != null) _Tab.tracking,
    ];
    final tab = tabs.contains(_tab) ? _tab : _Tab.payment;
    final short =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    final index = entry.lines.indexOf(line);
    PayrollPayslipContent content() => PayrollPayslipContent.of(
      context,
      snapshot: state.snapshot,
      view: month!.view,
      line: month.line,
    );
    return KubaPopin(
      overtitle:
          '${PayrollPaymentLabels.reference(l10n, entry)} · '
          '${PayrollPaymentLabels.title(context, entry)}',
      title: PaymentAgentName.fullOf(member, line.staffMemberId),
      width: AppDimensions.payAgentWidth,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PaymentAgentHead(entry: entry, payment: payment, member: member),
          if (tabs.length > 1)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: HrSegments<_Tab>(
                semanticsLabel: l10n.payrollPaymentsViewLabel,
                selected: tab,
                onSelected: (tab) => setState(() => _tab = tab),
                options: [
                  for (final value in tabs)
                    (
                      value: value,
                      label: _label(l10n, value, short: short),
                      dot: null,
                      count: null,
                    ),
                ],
              ),
            ),
          switch (tab) {
            _Tab.payment => PaymentAgentTab(
              entry: entry,
              payment: payment,
              book: state.book,
              onCancel: widget.onCancelPayout,
            ),
            _Tab.calc => KubaPopinCard(
              child: PayrollCalcView(content: content(), month: month!),
            ),
            _Tab.payslip => Center(
              child: PayrollPayslipSheet(content: content()),
            ),
            _Tab.tracking => KubaPopinCard(
              child: PaymentPayoutList(payouts: payment.tracking),
            ),
          },
        ],
      ),
      foot: _foot(context, l10n, entry, index),
    );
  }

  static String _label(
    AppLocalizations l10n,
    _Tab tab, {
    required bool short,
  }) => switch (tab) {
    _Tab.payment =>
      short
          ? l10n.payrollPaymentsTabPaymentShort
          : l10n.payrollPaymentsTabPayment,
    _Tab.calc => l10n.payrollPaymentsTabCalc,
    _Tab.payslip =>
      short
          ? l10n.payrollPaymentsTabPayslipShort
          : l10n.payrollPaymentsTabPayslip,
    _Tab.tracking => l10n.payrollPaymentsTabTracking,
  };

  Widget _foot(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentEntry entry,
    int index,
  ) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton.outlined(
            constraints: const BoxConstraints.tightFor(
              width: AppDimensions.minTouchTarget,
              height: AppDimensions.minTouchTarget,
            ),
            tooltip: l10n.payrollPaymentsAgentPrevious,
            onPressed: index > 0 ? () => _step(entry, -1) : null,
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Text(
              l10n.payrollPaymentsAgentPosition(
                '${index + 1}',
                entry.lines.length,
              ),
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          IconButton.outlined(
            constraints: const BoxConstraints.tightFor(
              width: AppDimensions.minTouchTarget,
              height: AppDimensions.minTouchTarget,
            ),
            tooltip: l10n.payrollPaymentsAgentNext,
            onPressed: index < entry.lines.length - 1
                ? () => _step(entry, 1)
                : null,
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
      KubaButton(
        label: l10n.payrollPaymentsAgentOpenRecord,
        icon: Icons.folder_open_outlined,
        tone: KubaButtonTone.outline,
        onPressed: () {
          Navigator.of(context).pop();
          widget.onOpenRecord(_staff);
        },
      ),
    ],
  );
}
