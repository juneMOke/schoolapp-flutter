import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_tranches.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_dialog_frame.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_fields.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_payout_proof.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_band.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_settlement_pill.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_pay_amount.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le règlement d'un salaire depuis la caisse (R5) : ce qui est dû, ce qui a
/// déjà été versé, un montant, un mode et sa preuve. S'ouvre **au-dessus** de
/// l'ordre ; le tampon confirme avant qu'il ne se referme.
class SalaryPayDialog extends StatefulWidget {
  final SalaryOrder order;
  final SalaryAgent agent;

  /// Dépose le versement ; rend le refus à montrer, ou `null`.
  final Future<String?> Function(PayrollDisbursementDraft draft) onPay;

  const SalaryPayDialog({
    super.key,
    required this.order,
    required this.agent,
    required this.onPay,
  });

  @override
  State<SalaryPayDialog> createState() => _SalaryPayDialogState();
}

class _SalaryPayDialogState extends State<SalaryPayDialog> {
  late final PayrollSettlement _settlement = widget.agent.settlement;
  late PayoutMode _mode = widget.agent.mode;
  late MobileMoneyOperator? _operator =
      _settlement.last?.operator ?? widget.agent.profile.operator;
  late final _amount = TextEditingController(
    text: PayrollPayAmount.format(
      PayrollPayAmount.initialOf(_settlement),
      widget.agent.currency,
    ),
  );
  late final _fields = PayrollPayoutControllers(
    phone: widget.agent.profile.payoutPhone,
    bankName: widget.agent.profile.bankName,
    bankAccount: widget.agent.profile.bankAccount,
  );
  bool _signed = false;
  bool _tried = false;
  bool _busy = false;
  String? _failure;
  PayrollDisbursementDraft? _paid;

  @override
  void dispose() {
    _fields.dispose();
    _amount.dispose();
    super.dispose();
  }

  int get _cents => AmountInput.toCents(_amount.text) ?? 0;

  PayrollDisbursementDraft get _draft => PayrollDisbursementDraft(
    month: widget.order.month,
    staffMemberId: widget.agent.id,
    validationGestureId: widget.order.view.header?.validationGestureId ?? '',
    amount: Money(_cents, widget.agent.currency),
    netInCents: widget.agent.netInCents,
    mode: _mode,
    operator: _operator,
    payoutPhone: _fields.phone.text,
    reference: _fields.reference.text,
    bankName: _fields.bankName.text,
    bankAccount: _fields.bankAccount.text,
    signedRegister: _signed,
  );

  void _changed() => setState(() => _failure = null);

  Future<void> _submit() async {
    if (_busy) return;
    final draft = _draft;
    if (DisbursePayrollUseCase.refusalOf(widget.order.view, draft) != null) {
      setState(() => _tried = true);
      return;
    }
    setState(() => _busy = true);
    final failure = await widget.onPay(draft);
    if (!mounted) return;
    setState(() {
      // Payé, le bouton reste fermé jusqu'à la fin du tampon.
      _busy = failure == null;
      _failure = failure;
      _paid = failure == null ? draft : null;
    });
  }

  String _sub(AppLocalizations l10n, PayrollDisbursementDraft draft) {
    final left = _settlement.remainingInCents - draft.amount.amountInCents;
    final amount = MoneyFormat.format(draft.amount);
    return left <= 0
        ? l10n.depSalPaidDone(amount, widget.agent.name)
        : l10n.depSalPaidLeft(
            amount,
            widget.agent.name,
            MoneyFormat.format(Money(left, widget.agent.currency)),
          );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Plus que le reste : cela se voit en tapant, et le bouton se ferme.
    final over = _paid == null && _cents > _settlement.remainingInCents;
    final refusal = _tried || over
        ? DisbursePayrollUseCase.refusalOf(widget.order.view, _draft)
        : null;
    final problem =
        _failure ??
        (refusal == null ? null : PayrollLabels.rule(l10n, refusal));
    final caption = AppTypography.labelSmall.copyWith(
      color: AppColors.textMutedAa,
      fontWeight: FontWeight.w700,
    );
    return SalaryDialogFrame(
      maxWidth: AppDimensions.depPayMaxWidth,
      eyebrow: l10n.depSalPayTitle(
        PayrollLabels.month(context, widget.order.month),
      ),
      title: widget.agent.name,
      overlay: switch (_paid) {
        final paid? => EtConfirmOverlay(
          label: l10n.depSalStamp(MoneyFormat.format(paid.amount)),
          sub: _sub(l10n, paid),
          onDone: () {
            if (context.mounted &&
                (ModalRoute.of(context)?.isCurrent ?? true)) {
              Navigator.of(context).pop(true);
            }
          },
        ),
        null => null,
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PayrollSettlementPill(status: _settlement.status),
          ),
          const SizedBox(height: AppSpacing.sm),
          PayrollSettlementBand(settlement: _settlement),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.depSalPayHistory(_settlement.disbursements.length),
            style: caption,
          ),
          if (_settlement.disbursements.isEmpty)
            Text(
              l10n.depSalPayHistoryNone,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            )
          else
            SalaryTranches(disbursements: _settlement.disbursements),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.depSalPayNew, style: caption),
          const SizedBox(height: AppSpacing.sm),
          PayrollPayAmount(
            settlement: _settlement,
            controller: _amount,
            onChanged: _changed,
          ),
          const SizedBox(height: AppSpacing.md),
          PayrollPayoutProof(
            mode: _mode,
            onMode: (mode) => setState(() {
              _mode = mode;
              _tried = false;
              _failure = null;
            }),
            operator: _operator,
            onOperator: (operator) => setState(() => _operator = operator),
            signed: _signed,
            onSigned: (value) => setState(() => _signed = value),
            controllers: _fields,
            onChanged: _changed,
          ),
          if (problem != null) ...[
            const SizedBox(height: AppSpacing.md),
            Semantics(
              liveRegion: true,
              child: PayrollTone.alert.notice(
                problem,
                icon: Icons.error_outline,
              ),
            ),
          ],
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.payrollCancel,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
        EteeloButton.primary(
          label: _cents > 0
              ? l10n.depSalPaySave(
                  MoneyFormat.format(Money(_cents, widget.agent.currency)),
                )
              : l10n.depSalPay,
          icon: SalaryLabels.modeIcon(_mode),
          onPressed: _busy || over ? null : _submit,
          fullWidth: false,
        ),
      ],
    );
  }
}
