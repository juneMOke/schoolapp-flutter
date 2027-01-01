import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_manual_arrear_form.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_choice.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_proofs.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 2 : d'où vient la dette, combien, de quel mois, et ses preuves.
class ManualNatureStep extends StatefulWidget {
  final PayrollManualArrearForm form;
  final PayrollPaymentSettings settings;
  final String currentMonth;
  final ValueChanged<PayrollManualArrearForm> onChanged;

  const ManualNatureStep({
    super.key,
    required this.form,
    required this.settings,
    required this.currentMonth,
    required this.onChanged,
  });

  /// Le nom d'une nature, et ce qu'elle recouvre.
  static (String, String, IconData) lookOf(
    AppLocalizations l10n,
    ManualArrearNature nature,
  ) => switch (nature) {
    ManualArrearNature.openingBalance => (
      l10n.payrollWizardNatureOpening,
      l10n.payrollWizardNatureOpeningHint,
      Icons.menu_book_outlined,
    ),
    ManualArrearNature.regularization => (
      l10n.payrollWizardNatureRegularization,
      l10n.payrollWizardNatureRegularizationHint,
      Icons.autorenew_rounded,
    ),
    _ => (
      l10n.payrollWizardNatureOther,
      l10n.payrollWizardNatureOtherHint,
      Icons.description_outlined,
    ),
  };

  @override
  State<ManualNatureStep> createState() => _ManualNatureStepState();
}

class _ManualNatureStepState extends State<ManualNatureStep> {
  late final _amount = TextEditingController(
    text: _form.amountInCents == 0
        ? ''
        : AmountInput.fromCents(_form.amountInCents),
  );
  late final _reason = TextEditingController(text: _form.reason);

  PayrollManualArrearForm get _form => widget.form;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final proofRequired =
        widget.settings.openingBalanceProofRequired &&
        _form.nature == ManualArrearNature.openingBalance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ResultsPanel(
          icon: Icons.sell_outlined,
          tone: AppColors.terreCuite,
          toneSoft: AppColors.terreCuiteSoft,
          title: l10n.payrollWizardNature,
          subtitle: l10n.payrollWizardNatureHint,
          child: WizardChoices(
            children: [
              for (final nature in widget.settings.manualArrearNatures)
                if (ManualNatureStep.lookOf(l10n, nature) case (
                  final title,
                  final hint,
                  final icon,
                ))
                  WizardChoice(
                    icon: icon,
                    title: title,
                    hint: hint,
                    selected: _form.nature == nature,
                    onTap: () =>
                        widget.onChanged(_form.copyWith(nature: nature)),
                  ),
            ],
          ),
        ),
        ResultsPanel(
          icon: Icons.payments_outlined,
          tone: AppColors.bleuArdoise,
          toneSoft: AppColors.finFeesIconBlueSoft,
          title: l10n.payrollWizardAmountPeriod,
          subtitle: l10n.payrollWizardAmountPeriodHint(_form.staff.length),
          child: _amountAndPeriod(context, l10n),
        ),
        ResultsPanel(
          icon: Icons.image_outlined,
          tone: AppColors.gestureWarn,
          toneSoft: AppColors.gestureWarnSoft,
          title: proofRequired
              ? l10n.payrollWizardProofRequired
              : l10n.payrollWizardProofOptional,
          child: WizardProofs(
            proofs: _form.proofs,
            required: proofRequired,
            titled: false,
            onChanged: (List<CapturedDocument> proofs) =>
                widget.onChanged(_form.copyWith(proofs: proofs)),
          ),
        ),
      ],
    );
  }

  Widget _amountAndPeriod(BuildContext context, AppLocalizations l10n) {
    final amount = EteeloTextInput(
      controller: _amount,
      label: '${l10n.payrollWizardPerAgent} (${_form.currency})',
      required: true,
      keyboardType: EteeloTextInputType.number,
      capitalization: EteeloTextCapitalization.none,
      onChanged: (text) => widget.onChanged(
        _form.copyWith(amountInCents: AmountInput.toCents(text) ?? 0),
      ),
    );
    final period = EteeloSelectInput<String>(
      label: _form.nature == ManualArrearNature.openingBalance
          ? l10n.payrollWizardOrigin
          : l10n.payrollWizardMonthConcerned,
      required: true,
      value: _form.month,
      items: [
        for (
          var back = 0;
          back <= widget.settings.manualArrearMaxMonths;
          back++
        )
          if (PayrollMonth.add(widget.currentMonth, -back) case final month)
            EteeloSelectItem(
              value: month,
              label: PayrollPaymentLabels.monthTitle(context, month),
            ),
      ],
      onChanged: (month) {
        if (month != null) widget.onChanged(_form.copyWith(month: month));
      },
    );
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HrSegments<String>(
              semanticsLabel: l10n.payrollWizardCurrency,
              selected: _form.currency,
              onSelected: (currency) =>
                  widget.onChanged(_form.copyWith(currency: currency)),
              options: [
                for (final currency in const [
                  CurrencyCode.usd,
                  CurrencyCode.cdf,
                ])
                  (value: currency, label: currency, dot: null, count: null),
              ],
            ),
          ),
          if (box.maxWidth < AppBreakpoints.dataTableCardsMax) ...[
            amount,
            period,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                Expanded(child: amount),
                Expanded(child: period),
              ],
            ),
          if (_form.amountInCents > 0)
            Text(
              l10n.payrollWizardMultiply(
                _form.staff.length,
                PayrollPaymentLabels.money(_form.amountInCents, _form.currency),
                PayrollPaymentLabels.money(_form.totalInCents, _form.currency),
              ),
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
              ),
            ),
          EteeloTextInput(
            controller: _reason,
            label: _form.nature == ManualArrearNature.other
                ? l10n.payrollPaymentsReasonField
                : l10n.payrollWizardReasonAdvised,
            placeholder: l10n.payrollWizardReasonHint,
            required: _form.nature == ManualArrearNature.other,
            minLines: 1,
            maxLines: 3,
            onChanged: (text) => widget.onChanged(_form.copyWith(reason: text)),
          ),
        ],
      ),
    );
  }
}
