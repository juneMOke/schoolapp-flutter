import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_batch.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Verser en lot » (R6) : un mode, une référence, un versement par agent.
class SalaryBatchBox extends StatefulWidget {
  final SalaryOrder order;

  /// Rend `true` quand le lot est parti : le cadre se referme.
  final Future<bool> Function(SalaryBatch batch, String reference) onPay;

  const SalaryBatchBox({super.key, required this.order, required this.onPay});

  @override
  State<SalaryBatchBox> createState() => _SalaryBatchBoxState();
}

class _SalaryBatchBoxState extends State<SalaryBatchBox> {
  final _reference = TextEditingController();
  PayoutMode? _mode;
  bool _tried = false;
  bool _busy = false;

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  void _pick(PayoutMode mode) => setState(() {
    _mode = _mode == mode ? null : mode;
    _tried = false;
    _reference.clear();
  });

  Future<void> _pay(SalaryBatch batch) async {
    if (_busy) return;
    if (!SalaryBatch.isReference(_reference.text)) {
      setState(() => _tried = true);
      return;
    }
    setState(() => _busy = true);
    final done = await widget.onPay(batch, _reference.text.trim());
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (done) _mode = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final batches = {
      for (final mode in SalaryBatch.modes)
        mode: SalaryBatch.of(widget.order, mode),
    };
    final batch = batches[_mode];
    return ExpenseSheetCard(
      icon: Icons.layers_outlined,
      accent: AppColors.bleuArdoise,
      title: l10n.depSalBatch,
      hint: l10n.depSalBatchHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final MapEntry(key: mode, value: lot) in batches.entries)
                _modeButton(l10n, mode, lot.count),
            ],
          ),
          if (batch != null && batch.count > 0)
            EtRiseIn(
              key: ValueKey(_mode),
              offset: const Offset(0, AppDimensions.finBillRise),
              duration: AppMotion.emphasis,
              child: _form(l10n, batch),
            ),
        ],
      ),
    );
  }

  Widget _modeButton(AppLocalizations l10n, PayoutMode mode, int count) {
    final on = _mode == mode && count > 0;
    final ink = SalaryLabels.modeInk(mode);
    return OutlinedButton.icon(
      onPressed: count == 0 || _busy ? null : () => _pick(mode),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, AppDimensions.depRowButton),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        textStyle: AppTypography.depControl.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        foregroundColor: ink,
        backgroundColor: on ? SalaryLabels.modeSoft(mode) : null,
        side: BorderSide(
          color: on
              ? ink
              : count == 0
              ? AppColors.borderStrong
              : AppColors.financeInk,
        ),
      ),
      icon: Icon(
        SalaryLabels.modeIcon(mode),
        size: AppDimensions.depRowActionIcon,
      ),
      label: Text(l10n.depSalCounter(PayrollLabels.mode(l10n, mode), count)),
    );
  }

  String _names(List<SalaryAgent> agents) => [
    for (final agent in agents) agent.member?.firstName ?? agent.name,
  ].join(', ');

  Widget _form(AppLocalizations l10n, SalaryBatch batch) {
    final short = _tried && !SalaryBatch.isReference(_reference.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: AppSpacing.lg, color: AppColors.border),
        if (batch.ready.isNotEmpty)
          Text(
            l10n.depSalBatchWho(
              batch.ready.length,
              SalaryLabels.amounts(batch.amounts),
              _names(batch.ready),
            ),
            style: AppTypography.bodySmall,
          ),
        if (batch.incomplete.isNotEmpty)
          Text(
            l10n.depSalBatchMissing(_names(batch.incomplete)),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.feeStatusPartialInk,
            ),
          ),
        if (batch.ready.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          EteeloTextInput(
            controller: _reference,
            label: batch.mode == PayoutMode.bank
                ? l10n.depSalBatchRefBank
                : l10n.depSalBatchRefMobile,
            required: true,
            capitalization: EteeloTextCapitalization.none,
            errorText: short ? l10n.depSalRefShort : null,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: EteeloButton.primary(
              label: l10n.depSalBatchPay,
              icon: Icons.check_rounded,
              onPressed: _busy ? null : () => _pay(batch),
              fullWidth: false,
            ),
          ),
        ],
      ],
    );
  }
}
