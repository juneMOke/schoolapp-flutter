import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_share.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_config_texts.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_choices.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/sections/payroll_config_legal.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Paiements : ce que les assistants proposent, qui approuve, ce qu'une
/// déclaration exige. Ni caisse par mode, ni « bloquer sans fonds » : seules
/// les espèces sont suivies, et l'écran avertit (contrat §11).
class PayrollConfigPayments extends StatelessWidget {
  final PayrollConfigForm form;

  const PayrollConfigPayments({super.key, required this.form});

  static String _name(String name) => PayrollSettingsDiff.paymentField(name);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    final payments = draft.edited.payments;
    final saved = draft.base.payments;
    final touched = draft.touched;
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.payments,
      form: form,
      children: [
        PayrollConfigFields(
          children: [
            PayrollConfigInput(
              form: form,
              field: _name('defaultSharePercent'),
              label: l10n.payrollCfgShare,
              unit: l10n.payrollCfgUnitOfNet,
              hint: l10n.payrollCfgShareHint,
            ),
            _rounding(context, l10n, modified: touched),
          ],
        ),
        Semantics(
          header: true,
          child: Text(
            l10n.payrollCfgApproval,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.financeInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        PayrollConfigSwitch(
          form: form,
          field: _name('circuitRequired'),
          hint: l10n.payrollCfgCircuitHint,
          value: payments.circuitRequired,
          onChanged: (value) =>
              draft.editPayments((p) => p.copyWith(circuitRequired: value)),
        ),
        PayrollConfigSwitch(
          form: form,
          field: _name('declarationEnabled'),
          hint: l10n.payrollCfgDeclarationHint,
          value: payments.declarationEnabled,
          onChanged: (value) =>
              draft.editPayments((p) => p.copyWith(declarationEnabled: value)),
        ),
        PayrollConfigFields(
          children: payrollConfigPerCurrency(
            context,
            form,
            field: (c) => PayrollConfigNumbers.limitKey('declarationLimits', c),
            label: l10n.payrollCfgLimit,
            unit: l10n.payrollCfgUnitNoLimit,
            hint: l10n.payrollCfgLimitHint,
          ),
        ),
        PayrollConfigSwitch(
          form: form,
          field: _name('declarationProofRequired'),
          hint: l10n.payrollCfgProofHint,
          value: payments.declarationProofRequired,
          onChanged: (value) => draft.editPayments(
            (p) => p.copyWith(declarationProofRequired: value),
          ),
        ),
        PayrollConfigHint(l10n.payrollCfgFundsNote),
        PayrollConfigChoices(
          title: l10n.payrollCfgMethods,
          addLabel: l10n.payrollCfgChoiceAddMethod,
          modified: touched.contains(_name('approvalMethods')),
          readOnly: form.readOnly,
          choices: payments.approvalMethods,
          saved: saved.approvalMethods,
          onChanged: (list) =>
              draft.editPayments((p) => p.copyWith(approvalMethods: list)),
        ),
        PayrollConfigChoices(
          title: l10n.payrollCfgReasons,
          addLabel: l10n.payrollCfgChoiceAddReason,
          modified: touched.contains(_name('flagReasons')),
          readOnly: form.readOnly,
          choices: payments.flagReasons,
          saved: saved.flagReasons,
          onChanged: (list) =>
              draft.editPayments((p) => p.copyWith(flagReasons: list)),
        ),
      ],
    );
  }

  Widget _rounding(
    BuildContext context,
    AppLocalizations l10n, {
    required Set<String> modified,
  }) {
    final draft = form.draft;
    final payments = draft.edited.payments;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        PayrollConfigLabel(
          l10n.payrollCfgRounding,
          modified: modified.contains(_name('defaultRoundingSteps')),
        ),
        for (final currency in draft.currencies)
          SegmentedTabFilter<int>(
            semanticsLabel: l10n.payrollCfgInCurrency(
              l10n.payrollCfgRounding,
              MoneyFormat.symbolOf(currency),
            ),
            wrap: true,
            enabled: !form.readOnly,
            style: _steps,
            selected: payments.roundingStepOf(currency),
            onSelected: (step) => draft.editPayments(
              (p) => p.copyWith(
                defaultRoundingSteps: {
                  ...p.defaultRoundingSteps,
                  currency: step,
                },
              ),
            ),
            options: [
              for (final step in {
                ...PayrollPaymentShare.stepsOf(currency),
                // Un pas posé ailleurs se montre, même hors de la liste.
                payments.roundingStepOf(currency),
              }.toList()..sort())
                SegmentedTabOption(
                  value: step,
                  label: PayrollConfigTexts.step(l10n, currency, step),
                ),
            ],
          ),
        PayrollConfigHint(l10n.payrollCfgRoundingHint),
      ],
    );
  }

  static const _steps = SegmentedTabFilterStyle(
    containerHeight: null,
    minimumTapTarget: AppDimensions.minTouchTarget,
    selectedBackgroundColor: AppColors.bleuArdoise,
    itemPadding: EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.sm,
    ),
  );
}
