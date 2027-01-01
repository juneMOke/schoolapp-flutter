import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/common/hr_segments.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_pager.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_share.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_field.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_amounts_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/common/payment_table_total.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_choice_chips.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 3 : la part à verser, son arrondi, puis chaque agent.
class SalariesAmountsStep extends StatelessWidget {
  final PayrollSalariesPlan plan;
  final PayrollSnapshot snapshot;
  final ValueChanged<PayrollSalariesChoices> onChanged;

  const SalariesAmountsStep({
    super.key,
    required this.plan,
    required this.snapshot,
    required this.onChanged,
  });

  static const List<int> _shares = [100, 75, 60, 50];

  PayrollSalariesChoices get _choices => plan.choices;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = plan.selected.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        ResultsPanel(
          icon: Icons.percent_rounded,
          tone: AppColors.gestureWarn,
          toneSoft: AppColors.gestureWarnSoft,
          title: l10n.payrollWizardShareTitle,
          subtitle: l10n.payrollWizardShareHint,
          child: _share(context, l10n),
        ),
        DashPager(
          total: rows.length,
          question: _choices.month,
          builder: (from, to) => SalariesAmountsTable(
            rows: rows.sublist(from, to),
            choices: _choices,
            snapshot: snapshot,
            onChanged: onChanged,
          ),
        ),
        PaymentTableTotal(
          label: [
            l10n.payrollPaymentsLineTotal(
              l10n.payrollPaymentsAgentsCount(rows.length),
            ),
            if (plan.adjustedCount > 0)
              l10n.payrollWizardAdjusted(plan.adjustedCount),
          ].join(' · '),
          muted: l10n.payrollWizardTotals(
            _money(plan.dueInCents),
            _money(plan.amountInCents),
            _money(plan.leftInCents),
          ),
        ),
      ],
    );
  }

  String _money(int cents) =>
      PayrollPaymentLabels.money(cents, _choices.currency);

  void _setShare(int share) => onChanged(
    _choices.copyWith(
      sharePercent: share.clamp(
        PayrollPaymentShare.minPercent,
        PayrollPaymentShare.maxPercent,
      ),
    ),
  );

  Widget _share(BuildContext context, AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      PayrollChoiceChips<int>(
        values: _shares,
        selected: _shares.contains(_choices.sharePercent)
            ? _choices.sharePercent
            : null,
        label: (share) => share == 100
            ? l10n.payrollWizardShareFull
            : l10n.payrollPaymentsSharePart(share),
        onSelected: _setShare,
      ),
      Row(
        children: [
          Expanded(
            child: Slider(
              value: _choices.sharePercent.toDouble(),
              min: PayrollPaymentShare.minPercent.toDouble(),
              max: PayrollPaymentShare.maxPercent.toDouble(),
              divisions:
                  PayrollPaymentShare.maxPercent -
                  PayrollPaymentShare.minPercent,
              activeColor: AppColors.terreCuite,
              semanticFormatterCallback: (value) =>
                  l10n.payrollPaymentsSharePart(value.round()),
              onChanged: (value) => _setShare(value.round()),
            ),
          ),
          WizardField(
            text: '${_choices.sharePercent}',
            suffix: '%',
            semanticsLabel: l10n.payrollWizardShareTitle,
            width: AppDimensions.payWizardShare,
            onChanged: (text) {
              final share = int.tryParse(text.trim());
              if (share != null && share >= 1) _setShare(share);
            },
          ),
        ],
      ),
      Text(
        l10n.payrollWizardRounding,
        style: AppTypography.labelLarge.copyWith(color: AppColors.financeInk),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: HrSegments<int>(
          semanticsLabel: l10n.payrollWizardRounding,
          selected: _choices.roundingStepInCents,
          onSelected: (step) =>
              onChanged(_choices.copyWith(roundingStepInCents: step)),
          options: [
            for (final step in PayrollPaymentShare.stepsOf(_choices.currency))
              (
                value: step,
                label: step == 1
                    ? l10n.payrollWizardRoundingNone
                    : _whole(step),
                dot: null,
                count: null,
              ),
          ],
        ),
      ),
      Text(
        l10n.payrollWizardShareNote,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
    ],
  );

  /// « 5 $ » : un pas est toujours rond, ses décimales n'apprennent rien.
  String _whole(int step) =>
      '${AmountInput.fromCents(step)} '
      '${SalariesAmountsTable.symbolOf(_choices.currency)}';
}
