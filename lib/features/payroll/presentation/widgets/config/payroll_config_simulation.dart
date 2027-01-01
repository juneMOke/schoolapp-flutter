import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/segmented_tab_filter.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/amount_input.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_working_days.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_window.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_draft.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_simulation_result.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La simulation : ce que le barème en cours de saisie ferait d'un salaire. Le
/// moteur de la paie calcule ; une valeur en rouge n'y entre pas.
class PayrollConfigSimulation extends StatefulWidget {
  final PayrollConfigDraft draft;
  final String month;

  const PayrollConfigSimulation({
    super.key,
    required this.draft,
    required this.month,
  });

  /// Le brut d'exemple : 300 $, ou 600 000 FC.
  static int defaultGross(String currency) =>
      MoneyFormat.decimalsOf(currency) == 0 ? 60000000 : 30000;

  @override
  State<PayrollConfigSimulation> createState() =>
      _PayrollConfigSimulationState();
}

class _PayrollConfigSimulationState extends State<PayrollConfigSimulation> {
  late String _currency = widget.draft.base.firstCurrency;
  late final _gross = TextEditingController(text: _defaultGross);
  late final _days = TextEditingController(text: '$_reference');
  final _childcare = TextEditingController(text: '0');
  final _advance = TextEditingController(text: '0');

  int get _reference => PayrollWorkingDays.of(widget.month);

  String get _defaultGross => MoneyFormat.amountOnly(
    Money(PayrollConfigSimulation.defaultGross(_currency), _currency),
  );

  @override
  void dispose() {
    for (final controller in [_gross, _days, _childcare, _advance]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _pick(String currency) => setState(() {
    _currency = currency;
    _gross.text = _defaultGross;
    _childcare.text = '0';
    _advance.text = '0';
  });

  static int _cents(TextEditingController controller) =>
      AmountInput.toCentsOrZero(controller.text) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final gross = _cents(_gross);
    final symbol = MoneyFormat.symbolOf(_currency);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _head(l10n),
          const Divider(height: 1, color: AppColors.border),
          if (widget.draft.currencies.length > 1)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SegmentedTabFilter<String>(
                semanticsLabel: l10n.payrollTbCurrencyA11y,
                style: const SegmentedTabFilterStyle(
                  containerHeight: null,
                  minimumTapTarget: AppDimensions.minTouchTarget,
                ),
                selected: _currency,
                onSelected: _pick,
                options: [
                  for (final currency in widget.draft.currencies)
                    SegmentedTabOption(
                      value: currency,
                      label: MoneyFormat.symbolOf(currency) == r'$'
                          ? l10n.payrollTbDollars
                          : l10n.payrollTbFrancs,
                    ),
                ],
              ),
            ),
          _pair(
            _field(l10n.payrollCfgSimGross, _gross, symbol),
            _field(
              l10n.payrollCfgSimDays,
              _days,
              l10n.payrollCfgSimOfDays(_reference),
            ),
          ),
          _pair(
            _field(l10n.payrollCfgSimChildcare, _childcare, symbol),
            _field(l10n.payrollCfgSimAdvance, _advance, symbol),
          ),
          if (widget.draft.hasErrors)
            PayrollConfigHint(l10n.payrollCfgSimIgnored),
          if (gross <= 0)
            PayrollConfigHint(l10n.payrollCfgSimEmptyGross)
          else
            PayrollConfigSimulationResult(
              result: PayrollSettingsSimulation.run(
                widget.draft.effective,
                month: widget.month,
                currency: _currency,
                grossInCents: gross,
                workedDays: int.tryParse(_days.text.trim()),
                childcareInCents: _cents(_childcare),
                advanceInCents: _cents(_advance),
              ),
            ),
        ],
      ),
    );
  }

  Widget _head(AppLocalizations l10n) => Row(
    spacing: AppSpacing.md,
    children: [
      Container(
        width: AppDimensions.payrollCfgIcon,
        height: AppDimensions.payrollCfgIcon,
        decoration: const BoxDecoration(
          color: AppColors.finFeesIconBlueSoft,
          borderRadius: AppRadius.brMd,
        ),
        child: const Icon(
          Icons.percent_rounded,
          size: AppSpacing.lg,
          color: AppColors.bleuArdoise,
        ),
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.payrollCfgSimTitle,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            PayrollConfigHint(l10n.payrollCfgSimSub),
          ],
        ),
      ),
    ],
  );

  Widget _pair(Widget first, Widget second) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: PayrollWindow.isNarrow(context) ? AppSpacing.sm : AppSpacing.md,
    children: [
      Expanded(child: first),
      Expanded(child: second),
    ],
  );

  Widget _field(
    String label,
    TextEditingController controller,
    String unit,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.xs,
    children: [
      ExcludeSemantics(child: PayrollConfigLabel(label)),
      Semantics(
        label: label,
        child: TextField(
          controller: controller,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTypography.finance.copyWith(fontWeight: FontWeight.w700),
          decoration: payrollConfigDecoration(unit: unit),
        ),
      ),
    ],
  );
}
