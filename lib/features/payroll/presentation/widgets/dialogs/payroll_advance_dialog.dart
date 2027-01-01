import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_advance_rules.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_engine.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_choice_chips.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_advance_preview.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_advance_kind_picker.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_rule_failure.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_advance_request_use_cases.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Demander une avance ou un prêt : l'agent, le montant dans la devise de
/// son contrat, le mode souhaité, le motif, et l'échéancier. Rend la saisie.
///
/// [asRequest] (B5) : la saisie part en **demande de dépense** — validée par
/// la direction, décaissée par la caisse, qui choisit alors la paie de la
/// première retenue. Sans le type `STAFF_ADVANCE` (serveur pas encore à
/// jour, T11), l'avance s'accorde en direct, la première échéance sur le
/// mois en cours s'il est en brouillon, sinon le suivant.
class PayrollAdvanceDialog extends StatefulWidget {
  final PayrollSnapshot snapshot;
  final String today;
  final bool asRequest;

  const PayrollAdvanceDialog({
    super.key,
    required this.snapshot,
    required this.today,
    this.asRequest = false,
  });

  static Future<SalaryAdvanceDraft?> show(
    BuildContext context,
    PayrollAdvanceDialog dialog,
  ) => showKubaPopin<SalaryAdvanceDraft>(context, dialog);

  @override
  State<PayrollAdvanceDialog> createState() => _PayrollAdvanceDialogState();
}

class _PayrollAdvanceDialogState extends State<PayrollAdvanceDialog> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _detail = TextEditingController();
  String? _memberId;
  PayoutMode _mode = PayoutMode.cash;
  SalaryAdvanceReason? _reason;
  late int _installments = widget.snapshot.settings.minInstallments;
  bool _tried = false;

  late final String _firstMonth = PayrollAdvanceRules.defaultFirstMonth(
    widget.snapshot,
    widget.today,
  );

  @override
  void dispose() {
    _amount.dispose();
    _detail.dispose();
    super.dispose();
  }

  /// La devise du contrat qui paiera l'agent au mois de départ.
  String? get _currency {
    final memberId = _memberId;
    if (memberId == null) return null;
    final contract = PayrollAdvanceRules.contractFor(
      widget.snapshot,
      memberId,
      _firstMonth,
    );
    return contract == null
        ? null
        : PayrollEngine.currencyOf(
            contract,
            fallback: widget.snapshot.settings.firstCurrency,
          );
  }

  SalaryAdvanceDraft? get _draft {
    final memberId = _memberId;
    final currency = _currency;
    final cents = AmountInput.toCents(_amount.text);
    final reason = _reason;
    if (memberId == null ||
        currency == null ||
        cents == null ||
        reason == null) {
      return null;
    }
    return SalaryAdvanceDraft(
      staffMemberId: memberId,
      amount: Money(cents, currency),
      installments: _installments,
      firstMonth: _firstMonth,
      reason: reason,
      reasonDetail: _detail.text,
      mode: _mode,
      grantedOn: widget.today,
    );
  }

  PayrollRule? _refusalOf(SalaryAdvanceDraft draft) => widget.asRequest
      ? RequestSalaryAdvanceUseCase.refusalOf(widget.snapshot, draft)
      : PayrollAdvanceRules.refusalOf(widget.snapshot, draft);

  void _submit() {
    final draft = _draft;
    if (draft == null || _refusalOf(draft) != null) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = _draft;
    final refusal = draft == null ? null : _refusalOf(draft);
    final members = [
      for (final member in widget.snapshot.members)
        if (PayrollAdvanceRules.contractFor(
              widget.snapshot,
              member.id,
              _firstMonth,
            ) !=
            null)
          member,
    ];
    final loan = _installments > 1;
    final max = PayrollAdvanceRules.maxInstallmentsOf(widget.snapshot);
    final min = widget.snapshot.settings.minInstallments;
    return KubaPopin(
      onSubmit: _submit,
      width: AppDimensions.payrollDialogWidth,
      overtitle: widget.asRequest
          ? l10n.payrollAdvanceRequestEyebrow
          : l10n.menuHrPayroll,
      title: !widget.asRequest
          ? l10n.payrollAdvanceTitle
          : loan
          ? l10n.payrollLoansRequestLoan
          : l10n.payrollLoansRequestAdvance,
      unsaved: _memberId != null || _amount.text.trim().isNotEmpty,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          PayrollAdvanceKindPicker(
            loan: loan,
            maxMonths: max,
            // Ce que l'école a coupé ne se propose pas.
            canAdvance: min == 1,
            canLoan: max > 1,
            onLoan: (value) => setState(() => _installments = value ? 2 : 1),
          ),
          EteeloSelectInput<String>(
            label: l10n.payrollLoansAgent,
            required: true,
            value: _memberId,
            items: [
              for (final member in members)
                EteeloSelectItem(value: member.id, label: member.fullName),
            ],
            onChanged: (id) => setState(() => _memberId = id),
          ),
          EteeloTextInput(
            controller: _amount,
            label: _currency == null
                ? l10n.payrollLoansAmount
                : l10n.payrollLoansAmountIn(MoneyFormat.symbolOf(_currency!)),
            keyboardType: EteeloTextInputType.number,
            capitalization: EteeloTextCapitalization.none,
            required: true,
            onChanged: (_) => setState(() {}),
          ),
          _labelled(
            widget.asRequest
                ? l10n.payrollLoansDesiredMode
                : l10n.payrollAdvanceMode,
            PayrollChoiceChips<PayoutMode>(
              // Le virement ne se propose qu'à une demande : la caisse en
              // donnera la référence au décaissement.
              values: widget.asRequest
                  ? PayoutMode.values
                  : const [PayoutMode.cash, PayoutMode.mobileMoney],
              selected: _mode,
              label: (mode) => PayrollLabels.mode(l10n, mode),
              onSelected: (mode) => setState(() => _mode = mode),
            ),
          ),
          _labelled(
            l10n.payrollAdvanceReason,
            PayrollChoiceChips<SalaryAdvanceReason>(
              values: SalaryAdvanceReason.values,
              selected: _reason,
              label: (reason) => PayrollLabels.reason(l10n, reason),
              onSelected: (reason) => setState(() => _reason = reason),
            ),
          ),
          if (_reason == SalaryAdvanceReason.other)
            EteeloTextInput(
              controller: _detail,
              label: l10n.payrollAdvanceReasonDetail,
            ),
          if (loan)
            _labelled(
              l10n.payrollAdvanceInstallments,
              PayrollChoiceChips<int>(
                values: [for (var n = 2; n <= max; n++) n],
                selected: _installments,
                label: l10n.payrollAdvanceOver,
                onSelected: (n) => setState(() => _installments = n),
              ),
            ),
          if (widget.asRequest)
            PayrollTone.validated.notice(l10n.payrollAdvanceRequestNote)
          else
            _firstInstallment(l10n),
          if (draft != null)
            PayrollAdvancePreview(snapshot: widget.snapshot, draft: draft),
          if (_tried && (draft == null || refusal != null))
            PayrollTone.alert.notice(
              refusal != null
                  ? PayrollLabels.rule(l10n, refusal)
                  : _memberId == null
                  ? l10n.payrollAdvanceNeedAgent
                  : _reason == null
                  ? l10n.payrollAdvanceNeedReason
                  : l10n.payrollRuleInvalidAmount,
              icon: Icons.error_outline,
            ),
        ],
      ),
      actions: [
        KubaButton(
          tone: KubaButtonTone.outline,
          label: l10n.payrollCancel,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        KubaButton(
          label: widget.asRequest
              ? l10n.payrollAdvanceRequestSubmit
              : l10n.payrollAdvanceTitle,
          icon: Icons.send_outlined,
          onPressed: _submit,
        ),
      ],
    );
  }

  Widget _labelled(String label, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.xs,
    children: [
      Text(label, style: AppTypography.labelLarge),
      child,
    ],
  );

  /// La première échéance d'une avance accordée en direct ; une demande la
  /// choisit au décaissement.
  Widget _firstInstallment(AppLocalizations l10n) {
    final currentMonth = widget.today.substring(0, 7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.payrollAdvanceFirstMonth(
            PayrollLabels.month(context, _firstMonth),
          ),
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (_firstMonth != currentMonth)
          Text(
            l10n.payrollAdvanceFirstMonthNext(
              PayrollLabels.month(context, currentMonth),
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
      ],
    );
  }
}
