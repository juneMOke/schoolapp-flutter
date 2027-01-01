import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_gesture_access.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_advance_request.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_decisions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_steps.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_debt_document_button.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_person_cell.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une demande dans le circuit : l'agent, le montant, où elle en est, et le
/// seul geste possible à qui en a le droit — la direction approuve ou
/// refuse, la caisse décaisse. Les autres lisent qui est attendu.
class PayrollAdvanceCircuitRow extends StatefulWidget {
  final PayrollSnapshot snapshot;
  final PayrollAdvanceRequest request;

  const PayrollAdvanceCircuitRow({
    super.key,
    required this.snapshot,
    required this.request,
  });

  @override
  State<PayrollAdvanceCircuitRow> createState() => _CircuitRowState();
}

class _CircuitRowState extends State<PayrollAdvanceCircuitRow> {
  /// Un geste en vol : un second toucher ne repart pas avec la même copie.
  bool _busy = false;

  Future<void> _decide(ExpenseGesture gesture, String name) async {
    if (_busy) return;
    setState(() => _busy = true);
    await PayrollAdvanceDecisions.run(
      context,
      widget.request,
      gesture,
      name: name,
    );
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final request = widget.request;
    final pending = request.status == ExpenseStatus.pending;
    final member = widget.snapshot.member(request.staffMemberId);
    final name = member?.fullName ?? request.staffMemberId;
    final person = PayrollPersonCell(
      member: member,
      fallback: request.staffMemberId,
      below: Text(
        [
          ?request.number,
          PayrollAdvanceTexts.kind(l10n, request.block.installments),
          ?PayrollAdvanceTexts.reasonOf(l10n, request),
        ].join(' · '),
        style: _muted,
      ),
    );
    final steps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        PayrollAdvanceSteps(done: pending ? 1 : 2),
        Text(_note(context, l10n, pending), style: _muted),
      ],
    );
    final actions = _actions(context, l10n, pending, name);
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < AppBreakpoints.payrollListFullMin) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: [
              LeadingTrailingRow(
                gap: AppSpacing.md,
                leading: person,
                trailing: _amount(l10n),
              ),
              steps,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: actions,
              ),
            ],
          );
        }
        return Row(
          spacing: AppSpacing.lg,
          children: [
            Expanded(flex: 3, child: person),
            _amount(l10n),
            Expanded(flex: 6, child: steps),
            Flexible(
              flex: 5,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: actions,
              ),
            ),
          ],
        );
      },
    );
  }

  static final TextStyle _muted = AppTypography.bodySmall.copyWith(
    color: AppColors.textSecondary,
  );

  Widget _amount(AppLocalizations l10n) {
    final request = widget.request;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          MoneyFormat.format(request.amount),
          style: AppTypography.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text(
          PayrollAdvanceTexts.schedule(
            l10n,
            request.amount,
            request.block.installments,
          ),
          style: _muted,
        ),
      ],
    );
  }

  String _note(BuildContext context, AppLocalizations l10n, bool pending) {
    final decidedAt = widget.request.decidedAt;
    return pending || decidedAt == null
        ? l10n.payrollLoansFiledNote
        : l10n.payrollLoansApprovedNote(
            PayrollLabels.dated(context, decidedAt),
            widget.request.decidedByName ?? l10n.payrollNoValue,
          );
  }

  Widget _actions(
    BuildContext context,
    AppLocalizations l10n,
    bool pending,
    String name,
  ) {
    final gestures = pending
        ? const [ExpenseGesture.refuse, ExpenseGesture.approve]
        : const [ExpenseGesture.pay];
    final allowed = [
      for (final gesture in gestures)
        if (PermissionGate.allowsAccess(context, expenseGestureAccess(gesture)))
          gesture,
    ];
    VoidCallback? decide(ExpenseGesture gesture) =>
        _busy ? null : () => _decide(gesture, name);
    return Wrap(
      alignment: WrapAlignment.end,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        // Elle se signe avant de remettre l'argent.
        if (!pending)
          PayrollDebtDocumentButton(
            cubit: context.read<PayrollCubit>(),
            expenseId: widget.request.expenseId,
            name: name,
            number: widget.request.number,
          ),
        if (allowed.isEmpty)
          PayrollTag(
            pending
                ? l10n.payrollAdvanceWaitsDirection
                : l10n.payrollAdvanceWaitsCash,
            Icons.schedule_rounded,
            AppColors.gestureNeutral,
            AppColors.gestureNeutralSoft,
          ).pill(maxLines: 2),
        for (final gesture in allowed)
          switch (gesture) {
            ExpenseGesture.refuse => KubaButton(
              tone: KubaButtonTone.outline,
              label: l10n.payrollAdvanceRefuse,
              icon: Icons.cancel_outlined,
              onPressed: decide(gesture),
            ),
            ExpenseGesture.approve => KubaButton(
              label: l10n.payrollAdvanceApprove,
              icon: Icons.approval_outlined,
              onPressed: decide(gesture),
            ),
            _ => KubaButton(
              label: l10n.payrollAdvanceDisburse,
              icon: Icons.payments_outlined,
              onPressed: decide(gesture),
            ),
          },
      ],
    );
  }
}
